import Flutter
import ActivityKit
import UIKit
import UserNotifications
import FirebaseCore
import FirebaseCrashlytics

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Guardadas para republicar `didFinishLaunchingNotification` quando os plugins
  /// finalmente subirem — ver `didInitializeImplicitFlutterEngine`.
  private var savedLaunchOptions: [UIApplication.LaunchOptionsKey: Any]?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    savedLaunchOptions = launchOptions

    // Sobe o Firebase nativo antes de qualquer coisa: o Crashlytics precisa instalar
    // os handlers no launch, e o APNs devolve o device token para o FIRMessaging logo
    // em seguida. Sem isto só existia o Firebase do Dart, que sobe tarde demais — o
    // token do APNs se perdia e o Crashlytics nunca abria sessão no iOS.
    FirebaseApp.configure()

    // Registra o delegate ANTES do super para que flutter_local_notifications
    // consiga exibir notificações locais com o app em primeiro plano (iOS 10+).
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
      // Registra para APNs remotas (necessário para o FCM emitir token no iOS).
      UIApplication.shared.registerForRemoteNotifications()
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Com o ciclo de vida de cena os plugins só são registrados quando a cena conecta,
  /// depois de o UIKit já ter publicado `didFinishLaunchingNotification`. O
  /// firebase_messaging observa exatamente essa notificação para concluir
  /// `getInitialMessage` e instalar seu interceptor de APNs, então o observer nascia
  /// surdo e a chamada ficava pendurada para sempre. Republicamos uma única vez,
  /// agora que já existe quem escute.
  private func replayDidFinishLaunchingNotification() {
    var userInfo: [AnyHashable: Any] = [:]
    for (key, value) in savedLaunchOptions ?? [:] {
      userInfo[key.rawValue] = value
    }
    savedLaunchOptions = nil
    NotificationCenter.default.post(
      name: UIApplication.didFinishLaunchingNotification,
      object: UIApplication.shared,
      userInfo: userInfo
    )
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    var userInfo: [String: Any] = ["event": "apns_registration_failed"]
    if let nsError = error as? NSError {
      userInfo["code"] = nsError.code
      userInfo["domain"] = nsError.domain
    }
    userInfo["description"] = error.localizedDescription
    Crashlytics.crashlytics().record(error: NSError(domain: "APNs", code: 2, userInfo: userInfo))
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    replayDidFinishLaunchingNotification()
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WorkoutLive")!
    let channel = FlutterMethodChannel(name: "personalia/workout_live", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      // Permissão "Atividades ao Vivo": respondida antes do guard para que iOS < 17
      // devolva "unsupported" em vez de NotImplemented.
      switch call.method {
      case "liveActivitiesStatus":
        if #available(iOS 17.0, *) {
          result(ActivityAuthorizationInfo().areActivitiesEnabled ? "enabled" : "disabled")
        } else {
          result("unsupported")
        }
        return
      case "openSettings":
        guard let url = URL(string: UIApplication.openSettingsURLString) else { result(false); return }
        UIApplication.shared.open(url) { opened in result(opened) }
        return
      default: break
      }
      guard #available(iOS 17.0, *) else { result(FlutterMethodNotImplemented); return }
      Task { @MainActor in
        do {
          let args = call.arguments as? [String: Any] ?? [:]
          let state: WorkoutSnapshot?
          switch call.method {
          case "read": state = WorkoutActivityStore.read()
          case "localize":
            guard let json = args["json"] as? String else { throw NSError(domain: "WorkoutLive", code: 1) }
            state = try await WorkoutActivityStore.localize(json)
          case "weight":
            guard let id = args["id"] as? String, let name = args["name"] as? String,
                  let value = args["value"] as? String else { throw NSError(domain: "WorkoutLive", code: 2) }
            state = try await WorkoutActivityStore.weight(id: id, name: name, value: value)
          case "prepare":
            guard let json = args["json"] as? String else { throw NSError(domain: "WorkoutLive", code: 1) }
            state = try await WorkoutActivityStore.prepare(json)
          case "action":
            guard let action = args["action"] as? String, let id = args["id"] as? String,
                  let revision = args["revision"] as? Int else { throw NSError(domain: "WorkoutLive", code: 2) }
            if action == "rest" {
              _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            }
            state = try await WorkoutActivityStore.action(action, id: id, revision: revision)
          case "end": await WorkoutActivityStore.end(); state = nil
          default: result(FlutterMethodNotImplemented); return
          }
          result(try WorkoutActivityStore.json(state))
        } catch { result(FlutterError(code: "workout_live", message: error.localizedDescription, details: nil)) }
      }
    }
  }
}
