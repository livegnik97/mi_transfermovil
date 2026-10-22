import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerUssdChannel(binaryMessenger: engineBridge.applicationRegistrar.messenger())
  }

  private func registerUssdChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.npc.mi_transfermovil/ussd",
      binaryMessenger: binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let code = call.arguments as? String, !code.isEmpty else {
        result(FlutterError(code: "invalid_code", message: "USSD code is required", details: nil))
        return
      }
      switch call.method {
      case "sendUssd", "dialUssd":
        self?.executeUssd(code: code, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  //* iOS no tiene API silenciosa de USSD: se abre el Teléfono con el código
  //* percent-encoded (* -> %2A, # -> %23); iOS muestra su alerta de confirmación.
  private func executeUssd(code: String, result: @escaping FlutterResult) {
    guard let encoded = code.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
          let url = URL(string: "tel://\(encoded)") else {
      result(FlutterError(code: "invalid_code", message: "Cannot build USSD url", details: nil))
      return
    }
    UIApplication.shared.open(url, options: [:]) { success in
      if success {
        result(nil)
      } else {
        result(FlutterError(code: "open_failed", message: "Cannot open the Phone app", details: nil))
      }
    }
  }
}
