import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/l10n/l10n.dart';
import 'package:personalia_app/core/telemetry/app_telemetry.dart';
import 'package:personalia_app/features/execution_analysis/domain/exercise_rule_set.dart';
import 'package:personalia_app/features/execution_analysis/domain/execution_rule_catalog.dart';
import 'package:personalia_app/features/execution_analysis/presentation/execution_capture_screen.dart';
import 'package:personalia_app/features/execution_analysis/state/execution_analysis_controller.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/workout/presentation/swap_exercise_screen.dart';
import 'package:personalia_app/features/workout/presentation/widgets/exercise_list.dart';
import 'package:personalia_app/features/workout/presentation/widgets/exercise_video_sheet.dart';
import 'package:personalia_app/l10n/app_localizations.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeAppApi extends AppApi {
  _FakeAppApi() : super(Dio());

  @override
  Future<List<ExerciseVideo>> getExerciseVideos(String exerciseName) async =>
      [ExerciseVideo(title: 'Como fazer', url: 'https://example.com/v')];

  @override
  Future<List<ExerciseAlternative>> getExerciseAlternatives({
    required String exerciseName,
    String series = '3',
    String reps = '12',
    bool isCardio = false,
  }) async => [ExerciseAlternative(nome: 'Leg press')];
}

class _FakeLauncher extends UrlLauncherPlatform {
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

class _SquatRules implements RuleSetRepository {
  @override
  Future<ExerciseRuleSet> load(String exerciseKey) async => ExerciseRuleSet.fromJson(
    jsonDecode(File('test/fixtures/execution_rules/squat.json').readAsStringSync()) as Map<String, dynamic>,
  );

  @override
  Future<ExecutionRuleCatalog> catalog() async => ExecutionRuleCatalog([await load('squat')]);
}

Widget _app(Widget home) => ProviderScope(
  overrides: [
    appApiProvider.overrideWithValue(_FakeAppApi()),
    ruleSetRepositoryProvider.overrideWithValue(_SquatRules()),
  ],
  child: MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  final events = <(String, Map<String, Object?>)>[];

  setUp(() {
    events.clear();
    AppTelemetry.instance.eventObserver = (name, params) => events.add((name, params));
  });
  tearDown(() => AppTelemetry.instance.eventObserver = null);

  testWidgets('opening a video reports where the search came from', (tester) async {
    final launcher = _FakeLauncher();
    UrlLauncherPlatform.instance = launcher;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => showExerciseVideoSheet(context, exerciseName: 'Supino', source: VideoSource.todayList),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(events.where((e) => e.$1 == 'video_opened'), isEmpty);

    await tester.tap(find.text('Como fazer'));

    expect(events.last.$1, 'video_opened');
    expect(events.last.$2, {'source': 'today_list'});
    expect(launcher.opened, ['https://example.com/v']);
  });

  testWidgets('choosing an alternative reports the swap without exercise names', (tester) async {
    await tester.pumpWidget(_app(SwapExerciseScreen(
      args: SwapExerciseArgs(
        exercise: WorkoutExercise(nome: 'Agachamento', series: '3', repeticoes: '10'),
        source: SwapSource.execution,
      ),
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leg press'));

    expect(events.single.$1, 'exercise_swapped');
    expect(events.single.$2, {'source': 'execution'});
  });

  testWidgets('declining the camera consent is reported after the opening', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    const args = ExecutionCaptureArgs(exerciseKey: 'squat', exerciseName: 'Agachamento');
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const ExecutionCaptureScreen(args: args))),
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    // The camera screen shows an endless spinner, so pumpAndSettle would not return.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final l = AppLocalizations.of(tester.element(find.byType(AlertDialog)));

    await tester.tap(find.text(l.cancelar));
    await tester.pumpAndSettle();

    expect([for (final e in events) e.$1], ['execution_analysis_opened', 'execution_analysis_consent_declined']);
  });

  testWidgets('a camera that does not open is reported', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'execution_analysis_consent_v1': 'true'});
    // No camera plugin in the test host, so initialization fails.
    await tester.pumpWidget(_app(const ExecutionCaptureScreen(
      args: ExecutionCaptureArgs(exerciseKey: 'squat', exerciseName: 'Agachamento'),
    )));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    expect([for (final e in events) e.$1], ['execution_analysis_opened', 'execution_analysis_camera_failed']);
  });

  testWidgets('a video opened from the plan is tagged as such', (tester) async {
    UrlLauncherPlatform.instance = _FakeLauncher();
    await tester.pumpWidget(_app(Scaffold(
      body: ExerciseList(
        exercises: [WorkoutExercise(nome: 'Supino', series: '3', repeticoes: '10')],
        emptyMessage: '',
      ),
    )));
    await tester.tap(find.text('Supino'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Como fazer'));

    expect(events.last.$2, {'source': 'plan'});
  });
}
