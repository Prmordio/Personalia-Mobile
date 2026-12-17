import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personalia_app/core/network/token_storage.dart';
import 'package:personalia_app/core/remote_config/feature_flags.dart';
import 'package:personalia_app/features/auth/data/auth_api.dart';
import 'package:personalia_app/features/auth/presentation/signup_screen.dart';
import 'package:personalia_app/features/auth/state/signup_controller.dart';
import 'package:personalia_app/l10n/app_localizations.dart';

class _Storage extends TokenStorage {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> save(String value) async {}
  @override
  Future<void> clear() async {}
}

/// Controller que já começa no passo da senha, para testar só a tela desse passo.
class _PasswordStepController extends SignupController {
  _PasswordStepController({required bool phoneOn})
    : super(
        AuthApi(Dio()),
        _Storage(),
        ValueNotifier<int>(0),
        phoneOtpEnabled: () => phoneOn,
      ) {
    state = const SignupState(step: SignupStep.password, email: 'maria@example.com');
  }
}

bool _hasPhoneField(WidgetTester tester) => tester
    .widgetList<TextField>(find.byType(TextField))
    .any((field) => field.keyboardType == TextInputType.phone);

Future<void> _pump(WidgetTester tester, {required bool phoneOn}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        featureFlagsProvider.overrideWithValue(FeatureFlags(phoneOtpEnabled: phoneOn)),
        signupControllerProvider.overrideWith((ref) => _PasswordStepController(phoneOn: phoneOn)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SignupScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('phone field is not shown on the password step while the flag is off', (tester) async {
    await _pump(tester, phoneOn: false);
    await tester.pump();

    expect(_hasPhoneField(tester), isFalse);
  });

  testWidgets('phone field is shown on the password step when the flag is on', (tester) async {
    await _pump(tester, phoneOn: true);
    await tester.pump();

    expect(_hasPhoneField(tester), isTrue);
  });
}
