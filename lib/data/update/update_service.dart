// =============================================================================
// Built-in updater.
//
// Android: the full flow below. iOS (sideloaded .ipa): an app
// that isn't from the App Store can't replace itself, so only the check and
// the popup are used; "Mettre à jour" hands the new .ipa to SideStore
// (sidestore://install), which installs it over the current app. Without
// SideStore, the release page is opened instead.
//
//  1. check(): one request to the GitHub API of the official repository
//     (api.github.com, no account, no identifier sent), at most once per
//     launch. Picks the newest release allowed by the user's channel.
//  2. download(): the APK matching the device's architecture, into the app's
//     cache folder ("updates/").
//  3. verify() (native, Updater.kt): SHA-256 published by GitHub, package
//     name, version, and same signing certificate as the installed app.
//  4. install() (native): Android's normal update flow (PackageInstaller):
//     the system asks for confirmation, replaces the app and keeps all its
//     data (favorites, playlists, history, settings, cache).
//  5. cleanup(): the APK is deleted as soon as Android has copied it; at each
//     launch the download folder and unfinished install sessions are removed.
// =============================================================================

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_version.dart';
import '../../core/desktop.dart';
import '../../core/diagnostics.dart';
import '../../core/http.dart';
import '../../l10n/l10n.dart';
import '../settings/app_settings.dart';
import 'update_models.dart';

/// What the native side reports about the running app and the device.
class DeviceInfo {
  const DeviceInfo({
    required this.version,
    required this.abis,
    required this.sdkInt,
  });

  final AppVersion version;
  final List<String> abis;
  final int sdkInt;
}

/// Result of a finished install attempt that did not replace the app.
enum InstallOutcome { cancelled, conflict, storage, failure }

class UpdateException implements Exception {
  const UpdateException(this.message);
  final String message;
  @override
  String toString() => message;
}

class UpdateService {
  UpdateService(this._settings) {
    if (!isDesktop) _channel.setMethodCallHandler(_onNativeCall);
  }

  final AppSettings _settings;

  static const _channel = MethodChannel('org.osound/updater');

  /// Same folder as Updater.UPDATE_DIR on the native side.
  static const _updateDir = 'updates';

  /// Whether new versions are looked for on this platform.
  static bool get isSupported => Platform.isAndroid || Platform.isIOS || isDesktop;

  /// Whether the app can download and install the update itself (Android).
  /// iOS hands it to SideStore; computers open the release page, where the
  /// user downloads the installer (unsigned builds: the app must not
  /// replace itself without the user seeing it).
  static bool get canInstallInApp => Platform.isAndroid;

  final _dio = createSharedDio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {
      // GitHub requires a User-Agent; nothing identifying is sent.
      'User-Agent': 'Osound-updater',
      'Accept': 'application/vnd.github+json',
    },
  ));

  final _installResults = StreamController<InstallOutcome>.broadcast();

  /// Install attempts that ended without replacing the app.
  Stream<InstallOutcome> get installResults => _installResults.stream;

  bool _checkedThisLaunch = false;
  DeviceInfo? _device;

  Future<DeviceInfo> deviceInfo() async {
    final cached = _device;
    if (cached != null) return cached;
    if (!canInstallInApp) {
      // iOS: no APK to pick; the version is the one compiled in.
      return _device = DeviceInfo(
        version: AppVersion.tryParse(kAppVersion)!,
        abis: const [],
        sdkInt: 0,
      );
    }
    final raw = await _channel.invokeMapMethod<String, dynamic>('deviceInfo');
    final version = AppVersion.tryParse(raw?['versionName'] as String?);
    if (raw == null || version == null) {
      throw UpdateException(currentL10n.updateErrorVersion);
    }
    return _device = DeviceInfo(
      version: version,
      abis: (raw['abis'] as List).cast<String>(),
      sdkInt: raw['sdkInt'] as int,
    );
  }

  /// At launch: removes leftovers of a previous update and notes the
  /// running version. Returns the new version if the app was just updated.
  Future<AppVersion?> onLaunch() async {
    if (!isSupported) return null;
    try {
      if (canInstallInApp) await _channel.invokeMethod<void>('cleanup');
      final current = (await deviceInfo()).version;
      final previous = AppVersion.tryParse(_settings.lastRunVersion);
      await _settings.setLastRunVersion(current.toString());
      if (previous != null && current > previous) {
        diag.log('Mise à jour installée : $previous → $current');
        await _settings.setSkippedUpdateVersion(null);
        return current;
      }
    } catch (e) {
      diag.log('Mise à jour : nettoyage impossible ($e)');
    }
    return null;
  }

  /// Startup check: once per launch, never in manual mode, silent on error.
  /// Returns the release to offer, or null.
  Future<UpdateRelease?> checkAtStartup() async {
    if (!isSupported || _checkedThisLaunch) return null;
    _checkedThisLaunch = true;
    final channel = _settings.updateChannel;
    if (channel == UpdateChannel.manual) return null;
    try {
      final release = await check(channel);
      if (release == null) return null;
      if (release.version.toString() == _settings.skippedUpdateVersion) return null;
      return release;
    } catch (e) {
      diag.log('Mise à jour : vérification impossible ($e)');
      return null;
    }
  }

  /// Newest release of the official repository offered by [channel] (the
  /// "all" channel when checking by hand from manual mode), or null.
  Future<UpdateRelease?> check(UpdateChannel channel) async {
    final current = (await deviceInfo()).version;
    final response = await _dio.get<List<dynamic>>(
      'https://api.github.com/repos/$kUpdateRepoOwner/$kUpdateRepoName/releases',
      queryParameters: const {'per_page': 15},
    );
    final releases = [
      for (final r in response.data ?? const [])
        if (r is Map<String, dynamic>) ?UpdateRelease.fromJson(r),
    ].where((r) => canInstallInApp || pickIpa(r) != null);
    return pickUpdate(releases,
        current, channel == UpdateChannel.manual ? UpdateChannel.all : channel);
  }

  /// The APK of [release] for this device.
  Future<ReleaseAsset> assetFor(UpdateRelease release) async {
    final asset = pickAsset(release, (await deviceInfo()).abis);
    if (asset == null) {
      throw UpdateException(currentL10n.updateErrorNoFile);
    }
    return asset;
  }

  /// Downloads [asset] into the cache folder, reporting progress (0..1).
  Future<File> download(
    ReleaseAsset asset, {
    required void Function(double progress) onProgress,
    CancelToken? cancelToken,
  }) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/$_updateDir');
    await dir.create(recursive: true);
    final file = File('${dir.path}/${asset.name}');
    try {
      await _dio.downloadUri(
        asset.url,
        file.path,
        cancelToken: cancelToken,
        deleteOnError: true,
        options: Options(
          headers: const {'Accept': 'application/octet-stream'},
          receiveTimeout: const Duration(minutes: 2),
        ),
        onReceiveProgress: (received, total) {
          final size = total > 0 ? total : asset.size;
          if (size > 0) onProgress((received / size).clamp(0, 1).toDouble());
        },
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      throw UpdateException(currentL10n.updateErrorDownload(e.message ?? e.type.name));
    }
    return file;
  }

  /// Checks [file] before installing it; deletes it and throws if refused.
  Future<void> verify(File file, ReleaseAsset asset, UpdateRelease release) async {
    final reason = await _channel.invokeMethod<String>('verify', {
      'path': file.path,
      'sha256': asset.sha256,
      'versionName': release.version.toString(),
    });
    if (reason != null) {
      diag.error('Mise à jour refusée : $reason');
      throw UpdateException(verifyMessage(reason, currentL10n));
    }
  }

  /// Android 8+: whether Osound may install apps ("unknown sources").
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  Future<void> openInstallSettings() =>
      _channel.invokeMethod<void>('openInstallSettings');

  /// Hands the verified APK to Android, which shows its confirmation screen.
  Future<void> install(File file) async {
    try {
      await _channel.invokeMethod<void>('install', {'path': file.path});
    } on PlatformException catch (e) {
      throw UpdateException(currentL10n.updateErrorInstall(e.message ?? e.code));
    }
  }

  Future<void> openReleasesPage([String url = kReleasesPageUrl]) async {
    if (isDesktop) {
      await openInBrowser(url);
      return;
    }
    await _channel.invokeMethod<void>('openUrl', {'url': url});
  }

  /// iOS: asks SideStore to install the .ipa of [release]. Falls back to the
  /// release page when SideStore isn't installed (or the release has no
  /// .ipa).
  Future<void> installWithSideStore(UpdateRelease release) async {
    final ipa = pickIpa(release);
    var opened = false;
    if (ipa != null) {
      try {
        opened = await _channel.invokeMethod<bool>(
                'openSideStore', {'action': 'install', 'url': ipa.url.toString()}) ??
            false;
      } catch (_) {}
    }
    if (!opened) await openReleasesPage(release.pageUrl);
  }

  /// iOS: adds the Osound source to SideStore, so SideStore lists Osound and
  /// offers its updates. Returns false if SideStore isn't installed.
  Future<bool> addSideStoreSource() async {
    try {
      return await _channel.invokeMethod<bool>(
              'openSideStore', {'action': 'source', 'url': kSideStoreSourceUrl}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// iOS: when the app's signature expires (7 days after the last renewal
  /// with a free Apple ID), or null when it doesn't expire or is unknown.
  Future<DateTime?> signatureExpiry() async {
    if (!Platform.isIOS) return null;
    try {
      final ms = await _channel.invokeMethod<int>('signatureExpiry');
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  /// iOS: opens SideStore (to renew the signature). False if not installed.
  Future<bool> openSideStore() async {
    try {
      return await _channel.invokeMethod<bool>(
              'openSideStore', {'action': 'open'}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method != 'installStatus') return;
    final args = (call.arguments as Map).cast<String, dynamic>();
    final status = args['status'] as String?;
    if (status == 'success') return;
    diag.log('Mise à jour : installation $status (${args['message'] ?? ''})');
    _installResults.add(switch (status) {
      'cancelled' => InstallOutcome.cancelled,
      'conflict' => InstallOutcome.conflict,
      'storage' => InstallOutcome.storage,
      _ => InstallOutcome.failure,
    });
  }
}
