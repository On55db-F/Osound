import Flutter
import UIKit

// Osound on iOS.
//
// Besides the Flutter template, this file holds the small native pieces the
// Dart side needs on iOS (the Android equivalents are in MainActivity.kt and
// Updater.kt):
//  - "org.osound/security" setPrivateScreen: covers the app's content while
//    it is in the app switcher (lib/core/security.dart). iOS gives apps no
//    way to block screenshots, so only the app switcher is covered.
//  - "org.osound/updater" openUrl: opens the GitHub release page. A
//    sideloaded app can't replace itself, so the update popup only points
//    to the new .ipa (lib/data/update/update_service.dart).
//  - No cloud backup: the app's folders (library, settings, caches) are
//    excluded from iCloud and computer backups, like allowBackup="false" on
//    Android.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let privacyCover = PrivacyCover()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeAppDataFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OsoundNative") else {
      return
    }
    let messenger = registrar.messenger()

    FlutterMethodChannel(name: "org.osound/security", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "setPrivateScreen":
          self?.privacyCover.enabled = (call.arguments as? Bool) ?? false
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }

    FlutterMethodChannel(name: "org.osound/updater", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "openUrl":
          let args = call.arguments as? [String: Any]
          // Only the official repository's pages are opened.
          if let text = args?["url"] as? String,
            text.hasPrefix("https://github.com/On55db-F/Osound/"),
            let url = URL(string: text)
          {
            UIApplication.shared.open(url)
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  /// Documents (Hive storage) and Library (settings, caches, logs) are left
  /// out of iCloud and computer backups.
  private func excludeAppDataFromBackup() {
    let fm = FileManager.default
    let dirs: [FileManager.SearchPathDirectory] = [
      .documentDirectory, .applicationSupportDirectory, .libraryDirectory,
    ]
    for dir in dirs {
      guard var url = fm.urls(for: dir, in: .userDomainMask).first else { continue }
      try? fm.createDirectory(at: url, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? url.setResourceValues(values)
    }
  }
}

/// Covers the app's window with a blur while the app is not active (app
/// switcher), when the private screen is turned on.
final class PrivacyCover {
  var enabled = false {
    didSet { if !enabled { hide() } }
  }

  private var cover: UIView?

  init() {
    let center = NotificationCenter.default
    center.addObserver(
      forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.show() }
    center.addObserver(
      forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.hide() }
  }

  private func show() {
    guard enabled, cover == nil, let window = keyWindow() else { return }
    let view = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    view.frame = window.bounds
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(view)
    cover = view
  }

  private func hide() {
    cover?.removeFromSuperview()
    cover = nil
  }

  private func keyWindow() -> UIWindow? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
    return windows.first { $0.isKeyWindow } ?? windows.first
  }
}
