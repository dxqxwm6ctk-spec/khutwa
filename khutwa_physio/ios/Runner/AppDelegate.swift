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

    // Lets lib/core/app_icon.dart switch to the DarkIcon alternate icon
    // (see Info.plist CFBundleAlternateIcons) when the app opens in dark
    // mode, and back to the default icon otherwise.
    let channel = FlutterMethodChannel(
      name: "khutwa/app_icon",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "setAlternateIconName" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard UIApplication.shared.supportsAlternateIcons else {
        result(nil)
        return
      }
      let name = (call.arguments as? [String: Any])?["iconName"] as? String
      // Already on the requested icon: skip the call, which would otherwise
      // still round-trip and can briefly flash the system "icon changed"
      // alert on some iOS versions even when nothing actually changes.
      if UIApplication.shared.alternateIconName == name {
        result(nil)
        return
      }
      UIApplication.shared.setAlternateIconName(name) { error in
        if let error = error {
          result(FlutterError(code: "SET_ICON_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }
    }
  }
}
