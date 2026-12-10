import '../startup_task.dart';
import '../telemetry/app_telemetry.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Sistema exibe automaticamente quando há notification payload no FCM.
  // Nada a fazer aqui — apenas garantir que o handler esteja registrado.
}

/// Canal FCM para notificações gerais (diferente do canal rest_timer).
const _kChannelId = 'personalia_push';
const _kChannelName = 'Notificações PersonaliA';

class FcmService {
  FcmService._();
  static final instance = FcmService._();

  // Lazy getter — evita acesso ao Firebase antes de initializeApp() (ex: em testes).
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  final _localPlugin = FlutterLocalNotificationsPlugin();

  /// Rota pendente capturada quando o app estava encerrado e o usuário tocou na notificação.
  String? _pendingRoute;
  String? get pendingRoute => _pendingRoute;
  void clearPendingRoute() => _pendingRoute = null;

  /// Callback injetado pelo widget raiz para navegar via GoRouter.
  void Function(String route)? onRoute;

  /// Registro mais recente: o refresh do token sempre usa o callback atual.
  Future<void> Function(String token, String platform)? _registerCallback;
  bool _refreshSubscribed = false;

  /// Nenhuma etapa pode segurar a inicialização: no iOS `requestPermission` só
  /// retorna quando a pessoa responde ao diálogo do sistema, e as demais chamadas
  /// podem ficar penduradas esperando o APNs. Antes, uma única etapa travada
  /// estourava a task de startup inteira e o token nunca chegava a ser registrado.
  Future<T?> _stepValue<T>(String name, Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 8));
    } catch (error, stack) {
      recordStartupFailure('fcm.$name', error);
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: 'fcm_init_$name',
      );
      return null;
    }
  }

  Future<void> _step(String name, Future<void> Function() action) =>
      _stepValue<bool>(name, () async {
        await action();
        return true;
      });

  Future<void> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // O resultado só serve para desistir cedo quando a pessoa negou: o token do
    // APNs vem do `registerForRemoteNotifications` do AppDelegate e independe desta
    // autorização, então seguir sem resposta é melhor que travar o startup.
    final settings = await _stepValue(
      'request_permission',
      () => _messaging.requestPermission(alert: true, badge: true, sound: true),
    );
    if (settings?.authorizationStatus == AuthorizationStatus.denied) return;

    // iOS: exibir notificação mesmo com o app em foreground
    await _step(
      'foreground_options',
      () => _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      ),
    );

    // Android: inicializar plugin local para foreground (iOS usa a config acima)
    await _step(
      'local_plugin',
      () => _localPlugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: _onLocalNotificationTap,
      ),
    );
    await _step(
      'android_channel',
      () async => _localPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(const AndroidNotificationChannel(
            _kChannelId,
            _kChannelName,
            importance: Importance.high,
          )),
    );

    // Foreground (Android não exibe notificação FCM automaticamente)
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Background → foreground via toque na notificação
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageRoute);

    // App encerrado: captura rota para processar depois que o router estiver pronto
    final initial = await _stepValue(
      'initial_message',
      _messaging.getInitialMessage,
    );
    if (initial != null) {
      _trackOpened(initial.data['type'] as String?, coldStart: true);
      _pendingRoute = routeForType(initial.data['type'] as String?);
    }
  }

  /// iOS só emite o token do FCM depois que a Apple devolve o token do APNs, o que
  /// leva alguns segundos num cold start. Sem esperar, `getToken()` volta nulo e o
  /// aparelho nunca chega a ser registrado no backend.
  Future<bool> _awaitApnsToken() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      if (await _messaging.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    return false;
  }

  /// Chama após login para registrar/atualizar o FCM token no backend.
  /// [callback] faz o POST para users-api.
  Future<void> registerToken(
    Future<void> Function(String token, String platform) callback,
  ) async {
    final platform =
        defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
    _registerCallback = callback;
    try {
      if (platform == 'ios' && !await _awaitApnsToken()) {
        FirebaseCrashlytics.instance.recordError(
          StateError('APNs token unavailable'),
          StackTrace.current,
          reason: 'fcm_ios_apns_token_timeout',
        );
        return;
      }

      final token = await _messaging.getToken();
      if (token == null) {
        FirebaseCrashlytics.instance.recordError(
          StateError('FCM getToken returned NULL'),
          StackTrace.current,
          reason: 'fcm_${platform}_null_token',
        );
        return;
      }
      await callback(token, platform);

      // Uma assinatura só: registerToken roda de novo a cada mudança de auth.
      if (!_refreshSubscribed) {
        _refreshSubscribed = true;
        _messaging.onTokenRefresh.listen(_onTokenRefresh);
      }
    } catch (error, stack) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: 'fcm_register_token_failed',
      );
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    final platform =
        defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
    try {
      await _registerCallback?.call(token, platform);
    } catch (error, stack) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: 'fcm_refresh_callback_failed',
      );
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    _localPlugin.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // O tipo (não a rota) vai no payload: o toque precisa dele para a campanha.
      payload: pushPayload(message.data['type'] as String?),
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    // O plugin local é singleton: este callback também recebe o toque no alarme do
    // descanso (sem payload), que não pode tirar a pessoa da tela do treino.
    final payload = response.payload;
    if (!isPushPayload(payload)) return;
    final type = pushTypeFromPayload(payload!);
    _trackOpened(type, foreground: true);
    _navigate(routeForType(type));
  }

  static const _pushPayloadPrefix = 'push:';

  /// Payload da notificação local que espelha um push recebido em primeiro plano.
  static String pushPayload(String? type) => '$_pushPayloadPrefix${type ?? ''}';

  /// Só notificações criadas por [pushPayload] navegam; as demais (alarme) são ignoradas.
  static bool isPushPayload(String? payload) =>
      payload != null && payload.startsWith(_pushPayloadPrefix);

  static String? pushTypeFromPayload(String payload) {
    final type = payload.substring(_pushPayloadPrefix.length);
    return type.isEmpty ? null : type;
  }

  void _handleMessageRoute(RemoteMessage message) {
    final type = message.data['type'] as String?;
    _trackOpened(type);
    _navigate(routeForType(type));
  }

  void _trackOpened(
    String? type, {
    bool coldStart = false,
    bool foreground = false,
  }) {
    AppTelemetry.instance.event('push_opened', {
      'campaign': pushCampaign(type),
      'app_state': coldStart
          ? 'terminated'
          : foreground
          ? 'foreground'
          : 'background',
    });
  }

  /// Campanha do push para o Analytics: só tipos conhecidos (enviados pelo janitor/
  /// notifier/trainer em `data.type`); o resto vira `other`.
  static String pushCampaign(String? type) {
    const known = {
      'rest_timer',
      'workout_regua',
      'stale_workout',
      'medidas_regua',
      'weekly_summary',
      'subscription',
      'subscription_expired',
      'workout_ready',
      'referral_bonus',
    };
    if (type == null || type.isEmpty) return 'none';
    if (known.contains(type)) return type;
    if (type.startsWith('subscription_funnel')) return 'subscription_funnel';
    return 'other';
  }

  static const _planTopics = {'trial', 'paid', 'expired', 'none'};

  /// Mantém o aparelho inscrito só no tópico `plan_<plano>` atual (campanhas
  /// segmentadas direto pelo console do FCM). `null` (logout) remove todos.
  Future<void> setPlanTopic(String? plan) async {
    final platform = defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
    for (final candidate in _planTopics) {
      try {
        if (candidate == plan) {
          await _messaging.subscribeToTopic('plan_$candidate');
          debugPrint('[FCM] Subscribed to topic plan_$candidate');
        } else {
          await _messaging.unsubscribeFromTopic('plan_$candidate');
          debugPrint('[FCM] Unsubscribed from topic plan_$candidate');
        }
      } catch (e) {
        // iOS sem APNs token ainda / sem rede: tenta de novo no próximo sync.
        debugPrint('[FCM] topic plan_$candidate failed: $e');
        FirebaseCrashlytics.instance.log(
          '[FCM] Topic subscription failed on $platform for plan_$candidate: $e',
        );
      }
    }
  }

  void _navigate(String route) {
    if (onRoute != null) {
      onRoute!(route);
    } else {
      _pendingRoute = route;
    }
  }

  static String routeForType(String? type) {
    switch (type) {
      case 'rest_timer':
        return '/workout/today';
      case 'workout_regua':
      case 'stale_workout':
        return '/workout/today';
      case 'medidas_regua':
        return '/reports/body';
      case 'weekly_summary':
        return '/reports';
      case 'subscription':
      case 'subscription_expired':
      case 'subscription_funnel':
        return '/home';
      default:
        return '/home';
    }
  }
}
