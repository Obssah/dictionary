import Flutter
import UIKit
import WidgetKit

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
    // The other side of lib/core/phone.dart.
    FlutterMethodChannel(name: "harari/phone", binaryMessenger: engineBridge.applicationRegistrar.messenger())
      .setMethodCallHandler { call, result in
        switch call.method {
        case "setIcon":
          // iOS tells the learner about the change, and answers here once they tap OK.
          let name = call.arguments as? String ?? "teal"
          UIApplication.shared.setAlternateIconName(name == "teal" ? nil : "Gate-\(name)") { result($0 == nil) }
        case "icon":
          result(UIApplication.shared.alternateIconName ?? "teal")
        case "fillWidget":
          UserDefaults(suiteName: "group.com.obssah.harariDictionary")?.set(call.arguments, forKey: "content")
          WidgetCenter.shared.reloadAllTimelines()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }
}
