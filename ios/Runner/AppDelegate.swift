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
//  - "org.osound/updater": a sideloaded app can't replace itself, so
//    updates go through SideStore (lib/data/update/update_service.dart):
//    openSideStore asks SideStore to install the new .ipa
//    (sidestore://install?url=…) or to add the Osound source
//    (sidestore://source?url=…) and answers false when SideStore isn't
//    installed; openUrl opens a GitHub page (fallback); signatureExpiry
//    reads when the app's signature (provisioning profile) expires, so the
//    app can remind the user to renew it in SideStore before iOS blocks it;
//    openSideStore with action "open" just opens SideStore (renewal).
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
        case "signatureExpiry":
          // Milliseconds since 1970, or nil when there is no profile
          // (App Store, TrollStore…: nothing expires).
          if let date = AppDelegate.profileExpiry() {
            result(Int64(date.timeIntervalSince1970 * 1000))
          } else {
            result(nil)
          }
        case "openSideStore":
          let args = call.arguments as? [String: Any]
          if args?["action"] as? String == "open" {
            guard let url = URL(string: "sidestore://") else {
              result(false)
              return
            }
            UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
            return
          }
          guard let action = args?["action"] as? String,
            action == "install" || action == "source",
            let target = args?["url"] as? String,
            AppDelegate.isOfficial(target),
            var components = URLComponents(string: "sidestore://\(action)")
          else {
            result(false)
            return
          }
          components.queryItems = [URLQueryItem(name: "url", value: target)]
          guard let url = components.url else {
            result(false)
            return
          }
          // Completes with false when no installed app handles sidestore://.
          UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
        case "openUrl":
          let args = call.arguments as? [String: Any]
          // Only the official repository's pages are opened.
          if let text = args?["url"] as? String,
            AppDelegate.isOfficial(text),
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

  /// Expiration date of the provisioning profile embedded by the signing
  /// tool (SideStore, AltStore…). The profile is a signed (CMS) container
  /// whose payload is a plain XML property list.
  static func profileExpiry() -> Date? {
    guard
      let path = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision"),
      let data = FileManager.default.contents(atPath: path),
      let start = data.range(of: Data("<?xml".utf8)),
      let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex),
      let plist = try? PropertyListSerialization.propertyList(
        from: data.subdata(in: start.lowerBound..<end.upperBound), options: [], format: nil)
        as? [String: Any]
    else { return nil }
    return plist["ExpirationDate"] as? Date
  }

  /// Only the official repository's pages and files are opened.
  static func isOfficial(_ url: String) -> Bool {
    url.hasPrefix("https://github.com/On55db-F/Osound/")
      || url.hasPrefix("https://github.com/On55db-F/Osound#")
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
