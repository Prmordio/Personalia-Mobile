// ADR 0003: sugestão de carga + celebração de PR. Cobre o que workout_summary_weight_parsing_test.dart
// não cobre: mapeamento JSON do contrato workout-execution 1.0.0, estado efêmero do PR no
// RestTimerNotifier, a faixa/chip/seção condicionadas ao kill-switch `load_progression_enabled`,
// e o botão "Finalizar exercício" esperando a response antes de fechar a tela.
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personalia_app/core/remote_config/feature_flags.dart';
import 'package:personalia_app/features/execution_analysis/state/execution_analysis_controller.dart';
import 'package:personalia_app/features/execution_analysis/domain/execution_rule_catalog.dart';
import 'package:personalia_app/features/home/data/app_api.dart';
import 'package:personalia_app/features/home/state/today_workout_override.dart';
import 'package:personalia_app/features/workout/data/exercise_image_provider.dart';
import 'package:personalia_app/features/workout/data/workout_summary.dart';
import 'package:personalia_app/features/workout/presentation/rest_timer_screen.dart';
import 'package:personalia_app/features/workout/presentation/today_workout_screen.dart';
import 'package:personalia_app/features/workout/presentation/workout_finish_screen.dart';
import 'package:personalia_app/features/workout/state/rest_timer_controller.dart';
import 'package:personalia_app/features/workout/state/workout_live_activity.dart';
import 'package:personalia_app/features/workout/state/workout_session_cache.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

class _Store implements WorkoutCacheStore {
  String? value;
  @override
  Future<String?> read(String key) async => value;
  @override
  Future<void> write(String key, String value) async {
    this.value = value;
  }
}

class _RecordingApi extends AppApi {
  _RecordingApi(this.response) : super(Dio());
  Map<String, dynamic>? response;
  Object? error;
  Duration delay = Duration.zero;
  final requests = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>?> syncCachedWorkout(
    Map<String, dynamic> payload,
  ) async {
    if (delay > Duration.zero) await Future.delayed(delay);
    requests.add(payload);
    if (error != null) throw error!;
    return payload['_action'] == 'start' ? null : response;
  }
}

String _token() => 'x.${base64Url.encode(utf8.encode('{"sub":"test"}'))}.x';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LoadSuggestion.tryParse (contrato workout-execution 1.0.0)', () {
    test('computed com os dois números vira sugestão utilizável', () {
      final s = LoadSuggestion.tryParse({
        'kind': 'computed',
        'baselineWeightKg': 20.0,
        'suggestedWeightKg': 22.5,
      })!;
      expect(s.hasSuggestion, isTrue);
      expect(s.suggestedWeightKg, 22.5);
    });

    test('no-history nunca sugere nada', () {
      final s = LoadSuggestion.tryParse({'kind': 'no-history'})!;
      expect(s.hasSuggestion, isFalse);
    });

    test('kind desconhecido cai em sem sugestão, nunca quebra', () {
      final s = LoadSuggestion.tryParse({'kind': 'future-thing'})!;
      expect(s.hasSuggestion, isFalse);
    });

    test('campo ausente (null) não é o mesmo que no-history', () {
      expect(LoadSuggestion.tryParse(null), isNull);
    });
  });

  group('ExercisePersonalRecord/SessionPersonalRecord (PUT/PATCH responses)', () {
    test('resposta sem isPersonalRecord nunca é tratada como PR', () {
      final r = ExercisePersonalRecord.fromJson(null);
      expect(r.isPersonalRecord, isFalse);
      expect(r.previousMaxKg, isNull);
    });

    test('mapeia isPersonalRecord/previousMaxKg do PUT', () {
      final r = ExercisePersonalRecord.fromJson({
        'isPersonalRecord': true,
        'previousMaxKg': 40,
      });
      expect(r.isPersonalRecord, isTrue);
      expect(r.previousMaxKg, 40.0);
    });

    test('personalRecords[] vazio ou ausente nunca lança', () {
      expect(SessionPersonalRecord.listFrom(null), isEmpty);
      expect(SessionPersonalRecord.listFrom(<dynamic>[]), isEmpty);
    });

    test('mapeia cada item de personalRecords[]', () {
      final list = SessionPersonalRecord.listFrom([
        {'exerciseName': 'Supino', 'currentKg': 52.5, 'previousMaxKg': 50.0},
      ]);
      expect(list.single.exerciseName, 'Supino');
      expect(list.single.currentKg, 52.5);
      expect(list.single.previousMaxKg, 50.0);
    });
  });

  group('RestTimerNotifier PR state (ADR 0003)', () {
    test('setPersonalRecord nunca entra em toCache/fromCache', () {
      final timer = RestTimerNotifier(
        totalSeconds: 60,
        totalSets: 3,
        exerciseName: 'Supino',
      );
      timer.setWeight('25');
      timer.setPersonalRecord(isPersonalRecord: true, previousMaxKg: 20);
      expect(timer.state.isPersonalRecord, isTrue);
      final restored = RestTimerState.fromCache(timer.state.toCache());
      expect(restored.isPersonalRecord, isFalse);
      timer.dispose();
    });

    test('acknowledgePersonalRecord zera a flag sem perder previousMaxKg', () {
      final timer = RestTimerNotifier(
        totalSeconds: 60,
        totalSets: 3,
        exerciseName: 'Supino',
      );
      timer.setPersonalRecord(isPersonalRecord: true, previousMaxKg: 20);
      timer.acknowledgePersonalRecord();
      expect(timer.state.isPersonalRecord, isFalse);
      expect(timer.state.previousMaxKg, 20);
      timer.dispose();
    });

    test('acknowledgePersonalRecord sem PR pendente não faz nada', () {
      final timer = RestTimerNotifier(
        totalSeconds: 60,
        totalSets: 3,
        exerciseName: 'Supino',
      );
      timer.acknowledgePersonalRecord();
      expect(timer.state.isPersonalRecord, isFalse);
      timer.dispose();
    });
  });

  group('RestTimerScreen — chip e botão Finalizar', () {
    final exercise = WorkoutExercise(
      nome: 'Supino',
      series: '3',
      repeticoes: '10',
      descanso: '60s',
      loadSuggestion: const LoadSuggestion.computed(
        baseline: 20,
        suggested: 22.5,
      ),
    );

    // A família `restTimerProvider` só liga `cache.capture()` (e portanto o `logId` usado
    // pelo PUT) dentro da própria factory do provider — por isso os testes abaixo NUNCA
    // sobrescrevem `restTimerProvider` com um notifier à parte; leem o notifier real do
    // container depois de montar a tela.
    Future<ProviderContainer> pumpScreen(
      WidgetTester tester, {
      required _RecordingApi api,
      required WorkoutSessionCache cache,
      bool loadProgressionEnabled = true,
      required WorkoutExercise exercise,
    }) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        WorkoutLiveController.channel,
        (_) async => null,
      );
      final container = ProviderContainer(
        overrides: [
          exerciseImageProvider(exercise.nome).overrideWith((ref) async => null),
          executionRuleCatalogProvider.overrideWith(
            (ref) async => ExecutionRuleCatalog.empty,
          ),
          workoutSessionCacheProvider.overrideWithValue(cache),
          appApiProvider.overrideWithValue(api),
          featureFlagsProvider.overrideWithValue(
            FeatureFlags(loadProgressionEnabled: loadProgressionEnabled),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RestTimerScreen(args: RestTimerArgs(exercise: exercise)),
          ),
        ),
      );
      await tester.pump();
      return container;
    }

    Future<void> teardown(WidgetTester tester, ProviderContainer container) async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(WorkoutLiveController.channel, null);
    }

    testWidgets('mostra o chip e preenche o peso ao tocar', (tester) async {
      final cache = WorkoutSessionCache(_Store(), () async => _token());
      await cache.open('Treino A', [
        {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
      ]);
      final container = await pumpScreen(
        tester,
        api: _RecordingApi(null),
        cache: cache,
        exercise: exercise,
      );
      try {
        final timer = container.read(
          restTimerProvider(restTimerKeyFor(exercise)).notifier,
        );
        expect(find.byKey(const Key('load-suggestion-chip')), findsOneWidget);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pump();
        await tester.tap(find.byKey(const Key('load-suggestion-chip')));
        await tester.pump();
        expect(timer.state.weight, '22,5');
      } finally {
        await teardown(tester, container);
      }
    });

    testWidgets(
      'kill-switch desliga o chip mesmo com sugestão disponível',
      (tester) async {
        final cache = WorkoutSessionCache(_Store(), () async => _token());
        await cache.open('Treino A', [
          {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
        ]);
        final container = await pumpScreen(
          tester,
          api: _RecordingApi(null),
          cache: cache,
          loadProgressionEnabled: false,
          exercise: exercise,
        );
        try {
          expect(find.byKey(const Key('load-suggestion-chip')), findsNothing);
        } finally {
          await teardown(tester, container);
        }
      },
    );

    testWidgets('sem sugestão (no-history) não mostra o chip', (tester) async {
      final noSuggestion = WorkoutExercise(
        nome: 'Supino',
        series: '3',
        repeticoes: '10',
        descanso: '60s',
      );
      final cache = WorkoutSessionCache(_Store(), () async => _token());
      await cache.open('Treino A', [
        {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
      ]);
      final container = await pumpScreen(
        tester,
        api: _RecordingApi(null),
        cache: cache,
        exercise: noSuggestion,
      );
      try {
        expect(find.byKey(const Key('load-suggestion-chip')), findsNothing);
      } finally {
        await teardown(tester, container);
      }
    });

    testWidgets(
      'Finalizar exercício espera a response do PUT antes de fechar e marca o PR',
      (tester) async {
        final cache = WorkoutSessionCache(_Store(), () async => _token());
        await cache.open('Treino A', [
          {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
        ]);
        final api = _RecordingApi({
          'isPersonalRecord': true,
          'previousMaxKg': 20.0,
        })..delay = const Duration(milliseconds: 20);
        final l = lookupAppLocalizations(const Locale('pt'));
        final container = await pumpScreen(
          tester,
          api: api,
          cache: cache,
          exercise: exercise,
        );
        try {
          final timer = container.read(
            restTimerProvider(restTimerKeyFor(exercise)).notifier,
          );
          timer.setWeight('25');
          await tester.pump();
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
          await tester.pump();
          await tester.tap(find.text(l.restBtnFinishExercise));
          await tester.pump();
          // Enquanto a response não chega, mostra loading em vez do ícone de bandeira.
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          await tester.pumpAndSettle();
          expect(timer.state.isPersonalRecord, isTrue);
          expect(timer.state.previousMaxKg, 20.0);
          expect(
            api.requests.where((r) => r['_action'] == 'exercise'),
            isNotEmpty,
          );
        } finally {
          await teardown(tester, container);
        }
      },
    );

    testWidgets(
      'erro de rede no PUT não trava a tela: fecha sem celebrar',
      (tester) async {
        final cache = WorkoutSessionCache(_Store(), () async => _token());
        await cache.open('Treino A', [
          {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
        ]);
        final api = _RecordingApi(null)..error = StateError('offline');
        final l = lookupAppLocalizations(const Locale('pt'));
        final container = await pumpScreen(
          tester,
          api: api,
          cache: cache,
          exercise: exercise,
        );
        try {
          final timer = container.read(
            restTimerProvider(restTimerKeyFor(exercise)).notifier,
          );
          timer.setWeight('25');
          await tester.pump();
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
          await tester.pump();
          await tester.tap(find.text(l.restBtnFinishExercise));
          await tester.pumpAndSettle();
          expect(timer.state.isPersonalRecord, isFalse);
          expect(timer.state.finished, isTrue);
        } finally {
          await teardown(tester, container);
        }
      },
    );
  });

  group('TodayWorkoutScreen — faixa de celebração de PR', () {
    Widget buildApp(ProviderContainer container) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const TodayWorkoutScreen()),
            GoRoute(
              path: '/workout/rest-timer',
              builder: (_, _) => const _AutoPopStub(),
            ),
          ],
        ),
      ),
    );

    testWidgets(
      'exibe a faixa ao voltar com PR, nunca empilha a segunda, some ao tocar no X',
      (tester) async {
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          WorkoutLiveController.channel,
          (_) async => null,
        );
        final cache = WorkoutSessionCache(_Store(), () async => _token());
        final today = TodayWorkout(
          isRest: false,
          dayName: 'A',
          focusLabel: '',
          exercises: [
            WorkoutExercise(
              nome: 'Supino',
              series: '3',
              repeticoes: '10',
              descanso: '60s',
            ),
            WorkoutExercise(
              nome: 'Remada',
              series: '3',
              repeticoes: '10',
              descanso: '60s',
            ),
          ],
        );
        await cache.open('A', [
          for (final e in today.exercises)
            {
              'nome': e.nome,
              'series': e.series,
              'repeticoes': e.repeticoes,
              'descanso': e.descanso,
            },
        ]);
        final supino = RestTimerNotifier(
          totalSeconds: 60,
          totalSets: 3,
          exerciseName: 'Supino',
        );
        final remada = RestTimerNotifier(
          totalSeconds: 60,
          totalSets: 3,
          exerciseName: 'Remada',
        );
        final container = ProviderContainer(
          overrides: [
            workoutSessionCacheProvider.overrideWithValue(cache),
            effectiveTodayWorkoutProvider.overrideWith((ref) async => today),
            workoutHistoryProvider.overrideWith((ref) async => []),
            exerciseImageProvider('Supino').overrideWith((ref) async => null),
            exerciseImageProvider('Remada').overrideWith((ref) async => null),
            restTimerProvider(('Supino', 60, 3)).overrideWith((ref) => supino),
            restTimerProvider(('Remada', 60, 3)).overrideWith((ref) => remada),
          ],
        );
        try {
          await tester.pumpWidget(buildApp(container));
          await tester.pumpAndSettle();

          // Volta do exercício "Supino" já com PR marcado pela tela de execução.
          supino.setPersonalRecord(isPersonalRecord: true, previousMaxKg: 20);
          await tester.tap(find.text('Supino'));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('pr-celebration-banner')), findsOneWidget);
          expect(
            supino.state.isPersonalRecord,
            isFalse,
            reason: 'acknowledged ao exibir',
          );

          // Volta do "Remada" também com PR, antes do usuário fechar a primeira faixa.
          remada.setPersonalRecord(isPersonalRecord: true, previousMaxKg: 30);
          await tester.tap(find.text('Remada'));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('pr-celebration-banner')),
            findsOneWidget,
            reason: 'fila, nunca duas faixas empilhadas',
          );

          await tester.tap(find.byKey(const Key('pr-celebration-dismiss')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('pr-celebration-banner')), findsOneWidget);
          expect(remada.state.isPersonalRecord, isFalse);

          await tester.tap(find.byKey(const Key('pr-celebration-dismiss')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('pr-celebration-banner')), findsNothing);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          messenger.setMockMethodCallHandler(
            WorkoutLiveController.channel,
            null,
          );
        }
      },
    );
  });

  group('WorkoutFinishScreen — resumo de PRs da sessão', () {
    WorkoutSummary summary(WorkoutSessionCache cache) => WorkoutSummary(
      sessionId: cache.activeId,
      dayName: 'A',
      startedAt: cache.startedAt!,
      finishedAt: DateTime.now(),
      exercises: [
        const ExerciseSummary(
          nome: 'Supino',
          weight: '20',
          completedSets: 3,
          totalSets: 3,
          finished: true,
        ),
      ],
    );

    Future<ProviderContainer> pumpAndFinish(
      WidgetTester tester, {
      required WorkoutSessionCache cache,
      required _RecordingApi api,
      bool loadProgressionEnabled = true,
    }) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            WorkoutLiveController.channel,
            (_) async => null,
          );
      final container = ProviderContainer(
        overrides: [
          workoutSessionCacheProvider.overrideWithValue(cache),
          appApiProvider.overrideWithValue(api),
          featureFlagsProvider.overrideWithValue(
            FeatureFlags(loadProgressionEnabled: loadProgressionEnabled),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          WorkoutFinishScreen(summary: summary(cache)),
                    ),
                  ),
                  child: const Text('Open summary'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open summary'));
      await tester.pumpAndSettle();
      final l = lookupAppLocalizations(const Locale('en'));
      await tester.scrollUntilVisible(
        find.text(l.btnFinishWithoutCard),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(l.btnFinishWithoutCard));
      // Nunca pumpAndSettle aqui: se o resumo de PR abrir, o botão por baixo do diálogo modal
      // continua com o spinner de "_saving" (indeterminado) até o popUntil, o que faria
      // pumpAndSettle nunca terminar. Pumps com duração fixa bastam pra assentar a transição.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      return container;
    }

    testWidgets('personalRecords[] não vazio mostra o resumo de PRs', (
      tester,
    ) async {
      final cache = WorkoutSessionCache(_Store(), () async => _token());
      await cache.open('A', [
        {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
      ]);
      final api = _RecordingApi({
        'personalRecords': [
          {'exerciseName': 'Supino', 'currentKg': 52.5, 'previousMaxKg': 50.0},
        ],
      });
      final container = await pumpAndFinish(tester, cache: cache, api: api);
      try {
        expect(find.byKey(const Key('pr-summary-section')), findsOneWidget);
        expect(find.textContaining('Supino'), findsWidgets);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(WorkoutLiveController.channel, null);
      }
    });

    testWidgets('personalRecords[] vazio nunca mostra "sem recorde hoje"', (
      tester,
    ) async {
      final cache = WorkoutSessionCache(_Store(), () async => _token());
      await cache.open('A', [
        {'nome': 'Supino', 'series': '3', 'repeticoes': '10', 'descanso': '60s'},
      ]);
      final api = _RecordingApi({'personalRecords': <dynamic>[]});
      final container = await pumpAndFinish(tester, cache: cache, api: api);
      try {
        expect(find.byKey(const Key('pr-summary-section')), findsNothing);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(WorkoutLiveController.channel, null);
      }
    });

    testWidgets(
      'kill-switch nunca mostra o resumo mesmo com personalRecords[] do backend',
      (tester) async {
        final cache = WorkoutSessionCache(_Store(), () async => _token());
        await cache.open('A', [
          {
            'nome': 'Supino',
            'series': '3',
            'repeticoes': '10',
            'descanso': '60s',
          },
        ]);
        final api = _RecordingApi({
          'personalRecords': [
            {'exerciseName': 'Supino', 'currentKg': 52.5, 'previousMaxKg': 50.0},
          ],
        });
        final container = await pumpAndFinish(
          tester,
          cache: cache,
          api: api,
          loadProgressionEnabled: false,
        );
        try {
          expect(find.byKey(const Key('pr-summary-section')), findsNothing);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(WorkoutLiveController.channel, null);
        }
      },
    );
  });
}

class _AutoPopStub extends StatefulWidget {
  const _AutoPopStub();
  @override
  State<_AutoPopStub> createState() => _AutoPopStubState();
}

class _AutoPopStubState extends State<_AutoPopStub> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
