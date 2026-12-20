import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../telemetry/navigation_telemetry.dart';

import '../../features/account/presentation/edit_profile_screen.dart';
import '../../features/workout/presentation/execution_tutorial_screen.dart';
import '../../features/assistant/presentation/assistant_chat_screen.dart';
import '../../features/account/presentation/edit_training_preferences_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/password_login_screen.dart';
import '../../features/execution_analysis/presentation/execution_capture_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/menu/presentation/menu_screen.dart';
import '../../features/onboarding/data/onboarding_api.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/paywall/presentation/paywall_route.dart';
import '../../features/referral/presentation/referral_screen.dart';
import '../../features/reports/presentation/body_report_screen.dart';
import '../../features/reports/presentation/frequency_report_screen.dart';
import '../../features/reports/presentation/load_evolution_report_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/reports/presentation/volume_report_screen.dart';
import '../../features/home/data/app_api.dart';
import '../../features/workout/presentation/current_workout_screen.dart';
import '../../features/workout/presentation/last_workout_screen.dart';
import '../../features/workout/presentation/rest_timer_screen.dart';
import '../../features/workout/presentation/swap_exercise_screen.dart';
import '../../features/workout/presentation/today_workout_screen.dart';
import '../../features/workout/presentation/workout_day_detail_screen.dart';
import '../network/token_storage.dart';
import '../widgets/app_shell.dart';

GoRouter buildRouter({
  required TokenStorage tokenStorage,
  required ValueNotifier<int> refresh,
  required OnboardingApi onboardingApi,
}) {
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    observers: [TelemetryNavigatorObserver()],
    redirect: (context, state) async {
      String? token;
      try {
        token = await tokenStorage.read();
      } catch (_) {
        token = null;
      }
      final loggedIn = token != null;
      final loggingIn = state.matchedLocation.startsWith('/login');
      final onOnboarding = state.matchedLocation == '/onboarding';

      if (!loggedIn) return loggingIn ? null : '/login';

      // Falha transitória de rede na checagem de onboarding não deve travar o usuário fora
      // do app — fail-open (assume completo) e deixa a wizard ser reaberta manualmente se
      // necessário. Mas um 404 aqui é diferente: o backend não reconhece esse usuário (token
      // órfão, ex.: base local resetada em dev) — nesse caso força a wizard em vez de deixar
      // a Home quebrada tentando carregar dados de um usuário inexistente.
      var onboardingComplete = true;
      try {
        onboardingComplete = (await onboardingApi.getStatus()).completed;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          onboardingComplete = false;
        }
      } catch (_) {}

      if (!onboardingComplete && !onOnboarding) return '/onboarding';
      if (onboardingComplete && onOnboarding) return '/home';
      if (loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const PasswordLoginScreen(),
      ),
      GoRoute(
        path: '/login/register',
        builder: (context, state) => const SignupScreen(),
      ),
      // Keep old paths valid without restoring the removed choice/migration screens.
      GoRoute(
        path: '/login/phone',
        redirect: (context, state) => '/login/register',
      ),
      GoRoute(path: '/login/password', redirect: (context, state) => '/login'),
      GoRoute(path: '/login/access', redirect: (context, state) => '/login'),
      GoRoute(
        path: '/login/password/forgot',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(currentLocation: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/referral',
            builder: (context, state) => const ReferralScreen(),
          ),
          GoRoute(
            path: '/menu',
            builder: (context, state) => const MenuScreen(),
          ),
        ],
      ),
      // Paywall fora do onboarding (Home, Menu, "assinatura necessária"): tela cheia que
      // sobe como diálogo e devolve um PaywallOutcome a quem abriu.
      GoRoute(
        path: '/paywall',
        pageBuilder: (context, state) => MaterialPage<PaywallOutcome>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: PaywallRoutePage(
            source: normalizePaywallSource(state.uri.queryParameters['source']),
          ),
        ),
      ),
      // Histórico saiu do rodapé (virou item do Menu): tela cheia com voltar.
      GoRoute(
        path: '/workout/last',
        builder: (context, state) => const LastWorkoutScreen(),
      ),
      // Chat de dúvidas (botão flutuante). ?machine=1 = atalho "Pesquisar máquina" (abre a câmera).
      GoRoute(
        path: '/assistant',
        builder: (context, state) => AssistantChatScreen(
          openCameraOnStart: state.uri.queryParameters['machine'] == '1',
        ),
      ),
      GoRoute(
        path: '/reports/load-evolution',
        builder: (context, state) => const LoadEvolutionReportScreen(),
      ),
      GoRoute(
        path: '/reports/body',
        builder: (context, state) => const BodyReportScreen(),
      ),
      GoRoute(
        path: '/reports/volume',
        builder: (context, state) => const VolumeReportScreen(),
      ),
      GoRoute(
        path: '/reports/frequency',
        builder: (context, state) => const FrequencyReportScreen(),
      ),
      GoRoute(
        path: '/account/profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/account/preferences',
        builder: (context, state) => const EditTrainingPreferencesScreen(),
      ),
      GoRoute(
        path: '/workout/current',
        builder: (context, state) => const CurrentWorkoutScreen(),
      ),
      GoRoute(
        path: '/workout/today',
        builder: (context, state) => TodayWorkoutScreen(
          forceTour: state.uri.queryParameters['tour'] == '1',
        ),
      ),
      // Tutorial da execução: tela de exemplo (sem dados reais). `return=1` volta para a
      // execução real ao fechar (abertura automática).
      GoRoute(
        path: '/workout/tutorial/execution',
        builder: (context, state) => ExecutionTutorialScreen(
          source: state.uri.queryParameters['source'] ?? 'menu',
          returnWhenDone: state.uri.queryParameters['return'] == '1',
        ),
      ),
      GoRoute(
        path: '/workout/day',
        builder: (context, state) =>
            WorkoutDayDetailScreen(day: state.extra as WorkoutDay),
      ),
      GoRoute(
        path: '/workout/rest-timer',
        builder: (context, state) =>
            RestTimerScreen(args: state.extra as RestTimerArgs),
      ),
      GoRoute(
        path: '/workout/execution-analysis',
        builder: (context, state) =>
            ExecutionCaptureScreen(args: state.extra as ExecutionCaptureArgs),
      ),
      GoRoute(
        path: '/workout/swap-exercise',
        builder: (context, state) =>
            SwapExerciseScreen(args: state.extra as SwapExerciseArgs),
      ),
    ],
  );
}
