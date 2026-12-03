// =============================================================================
// Built-in updater: versions, releases and the choice of the right APK.
//
// Pure Dart (no I/O) so it can be unit tested.
// =============================================================================

import '../../l10n/app_localizations.dart';
import '../settings/app_settings.dart';

/// Official repository: the only place updates come from.
const kUpdateRepoOwner = 'On55db-F';
const kUpdateRepoName = 'Osound';
const kReleasesPageUrl =
    'https://github.com/$kUpdateRepoOwner/$kUpdateRepoName/releases';

/// iOS: the Osound source for SideStore (and AltStore), published with each
/// release. This address always points to the latest one.
const kSideStoreSourceUrl =
    '$kReleasesPageUrl/latest/download/osound-sidestore.json';

/// iOS: README section explaining how to install Osound with SideStore.
const kIosInstallGuideUrl =
    'https://github.com/$kUpdateRepoOwner/$kUpdateRepoName#install-on-ios-pre-release';

/// A MAJOR.MINOR.PATCH version ("v0.5.0", "0.5.0+12" and "0.5.0" all parse).
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  static final _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)(?:[+-].*)?$');

  static AppVersion? tryParse(String? text) {
    final m = _pattern.firstMatch(text?.trim() ?? '');
    if (m == null) return null;
    return AppVersion(
        int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) => other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// Whether [candidate] is worth offering to someone on [current] with
/// [channel].
bool isOfferedUpdate(
    AppVersion candidate, AppVersion current, UpdateChannel channel) {
  if (!(candidate > current)) return false;
  return switch (channel) {
    UpdateChannel.all => true,
    UpdateChannel.minor => candidate.major > current.major ||
        (candidate.major == current.major && candidate.minor > current.minor),
    UpdateChannel.major => candidate.major > current.major,
    UpdateChannel.manual => false,
  };
}

class ReleaseAsset {
  const ReleaseAsset({
    required this.name,
    required this.url,
    required this.size,
    this.sha256,
  });

  final String name;
  final Uri url;
  final int size;

  /// From GitHub's `digest` field ("sha256:…"), when present.
  final String? sha256;

  static ReleaseAsset? fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final url = Uri.tryParse(json['browser_download_url'] as String? ?? '');
    if (name is! String || url == null || !isOfficialDownload(url)) return null;
    final digest = json['digest'] as String?;
    return ReleaseAsset(
      name: name,
      url: url,
      size: (json['size'] as num?)?.toInt() ?? 0,
      sha256: digest != null && digest.startsWith('sha256:')
          ? digest.substring(7).toLowerCase()
          : null,
    );
  }
}

/// Only files published in the official repository's releases are accepted
/// (GitHub then redirects to its own download servers).
bool isOfficialDownload(Uri url) =>
    url.scheme == 'https' &&
    url.host == 'github.com' &&
    url.path.startsWith('/$kUpdateRepoOwner/$kUpdateRepoName/releases/download/');

class UpdateRelease {
  const UpdateRelease({
    required this.version,
    required this.tag,
    required this.notes,
    required this.pageUrl,
    required this.assets,
  });

  final AppVersion version;
  final String tag;

  /// Release body (the CHANGELOG section of that version), Markdown.
  final String notes;
  final String pageUrl;
  final List<ReleaseAsset> assets;

  /// Parses a GitHub API release. Drafts, pre-releases and tags that are not
  /// vX.Y.Z are ignored.
  static UpdateRelease? fromJson(Map<String, dynamic> json) {
    if (json['draft'] == true || json['prerelease'] == true) return null;
    final tag = json['tag_name'] as String?;
    final version = AppVersion.tryParse(tag);
    if (tag == null || version == null) return null;
    final assets = [
      for (final a in (json['assets'] as List? ?? const []))
        if (a is Map<String, dynamic>) ?ReleaseAsset.fromJson(a),
    ];
    return UpdateRelease(
      version: version,
      tag: tag,
      notes: (json['body'] as String? ?? '').trim(),
      pageUrl: json['html_url'] as String? ?? '$kReleasesPageUrl/tag/$tag',
      assets: assets,
    );
  }
}

/// Newest release in [releases] offered by [channel], or null.
UpdateRelease? pickUpdate(
  Iterable<UpdateRelease> releases,
  AppVersion current,
  UpdateChannel channel,
) {
  UpdateRelease? best;
  for (final r in releases) {
    if (!isOfferedUpdate(r.version, current, channel)) continue;
    if (best == null || r.version > best.version) best = r;
  }
  return best;
}

/// The APK of [release] for a device supporting [abis] (most preferred
/// first, as Android lists them):
///  1. the per-ABI APK `osound-vX.Y.Z-<abi>.apk` for the first ABI that has
///     one (smaller download);
///  2. otherwise the universal APK `osound-vX.Y.Z.apk`;
///  3. otherwise any APK (older naming).
ReleaseAsset? pickAsset(UpdateRelease release, List<String> abis) {
  final apks =
      release.assets.where((a) => a.name.toLowerCase().endsWith('.apk')).toList();
  for (final abi in abis) {
    for (final a in apks) {
      if (a.name.toLowerCase().endsWith('-${abi.toLowerCase()}.apk')) return a;
    }
  }
  final universal = 'osound-v${release.version}.apk';
  for (final a in apks) {
    if (a.name.toLowerCase() == universal) return a;
  }
  // Older releases: a single APK, whatever its name. Never a per-ABI APK of
  // an architecture this device doesn't support.
  const knownAbis = ['arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86'];
  for (final a in apks) {
    final name = a.name.toLowerCase();
    if (!knownAbis.any((abi) => name.endsWith('-$abi.apk'))) return a;
  }
  return null;
}

/// The iOS build of [release] (`osound-vX.Y.Z-ios.ipa`), or null when the
/// release has none (releases before the iOS pre-release).
ReleaseAsset? pickIpa(UpdateRelease release) {
  for (final a in release.assets) {
    if (a.name.toLowerCase().endsWith('.ipa')) return a;
  }
  return null;
}

/// iOS: remind the user to renew the app's signature when it expires within
/// this delay (SideStore normally renews it well before).
const kRenewalReminder = Duration(days: 2);

/// iOS: whether a signature expiring at [expiry] should be renewed now.
bool needsRenewal(DateTime expiry, DateTime now) =>
    expiry.difference(now) <= kRenewalReminder;

/// iOS: "in 5 days", "in 20 h", "expired"… for [expiry] seen at [now], in
/// the language of [l].
String renewalDelayLabel(DateTime expiry, DateTime now, AppLocalizations l) {
  final left = expiry.difference(now);
  if (left.isNegative) return l.delayExpired;
  if (left.inHours < 24) return l.delayHours(left.inHours.toString());
  return l.delayDays(left.inDays);
}

/// Release notes as plain text for the update dialog: Markdown emphasis
/// and links are simplified, list markers become bullets.
String plainReleaseNotes(String markdown) {
  final lines = <String>[];
  for (var line in markdown.split('\n')) {
    line = line.trimRight();
    line = line.replaceAllMapped(
        RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m.group(1)!);
    line = line.replaceAll('**', '').replaceAll('`', '');
    line = line.replaceFirstMapped(
        RegExp(r'^(\s*)[-*] '), (m) => '${m.group(1)}• ');
    line = line.replaceFirst(RegExp(r'^#+\s*'), '');
    lines.add(line);
  }
  return lines.join('\n').trim();
}

/// Text for a refusal code sent by the Android check of a downloaded APK
/// (Updater.kt `verifyReason`): "missing", "corrupt", "not_an_app",
/// `package:<name>`, `version:<version>`, "unreadable_signature",
/// "signature". An unknown code is shown as is.
String verifyMessage(String code, AppLocalizations l) {
  final colon = code.indexOf(':');
  final key = colon < 0 ? code : code.substring(0, colon);
  final detail = colon < 0 ? '' : code.substring(colon + 1);
  return switch (key) {
    'missing' => l.verifyMissing,
    'corrupt' => l.verifyCorrupt,
    'not_an_app' => l.verifyNotAnApp,
    'package' => l.verifyNotOsound(detail),
    'version' => l.verifyWrongVersion(detail),
    'unreadable_signature' => l.verifyUnreadableSignature,
    'signature' => l.verifySignatureMismatch,
    _ => code,
  };
}
