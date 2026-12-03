import 'package:flutter_test/flutter_test.dart';
import 'package:osound/data/settings/app_settings.dart';
import 'package:osound/data/update/update_models.dart';
import 'package:osound/l10n/l10n.dart';

UpdateRelease _release(String tag, List<String> assets,
        {bool prerelease = false, String host = 'github.com'}) =>
    UpdateRelease.fromJson({
      'tag_name': tag,
      'prerelease': prerelease,
      'draft': false,
      'body': '- **New**: thing',
      'html_url': 'https://github.com/On55db-F/Osound/releases/tag/$tag',
      'assets': [
        for (final name in assets)
          {
            'name': name,
            'size': 1000,
            'digest': 'sha256:ABCDEF',
            'browser_download_url':
                'https://$host/On55db-F/Osound/releases/download/$tag/$name',
          },
      ],
    })!;

void main() {
  group('AppVersion', () {
    test('parses tags and pubspec versions', () {
      expect(AppVersion.tryParse('v0.5.0'), const AppVersion(0, 5, 0));
      expect(AppVersion.tryParse('1.2.3+45'), const AppVersion(1, 2, 3));
      expect(AppVersion.tryParse('nightly'), isNull);
    });

    test('compares numerically', () {
      expect(AppVersion.tryParse('0.10.0')! > AppVersion.tryParse('0.9.9')!, isTrue);
      expect(AppVersion.tryParse('1.0.0')! > AppVersion.tryParse('1.0.0')!, isFalse);
    });
  });

  group('channels', () {
    const current = AppVersion(0, 5, 0);
    bool offered(String v, UpdateChannel c) =>
        isOfferedUpdate(AppVersion.tryParse(v)!, current, c);

    test('all offers every newer release', () {
      expect(offered('0.5.1', UpdateChannel.all), isTrue);
      expect(offered('0.5.0', UpdateChannel.all), isFalse);
      expect(offered('0.4.9', UpdateChannel.all), isFalse);
    });

    test('minor skips small fixes', () {
      expect(offered('0.5.1', UpdateChannel.minor), isFalse);
      expect(offered('0.6.0', UpdateChannel.minor), isTrue);
      expect(offered('1.0.0', UpdateChannel.minor), isTrue);
    });

    test('major only offers a new first number', () {
      expect(offered('0.6.0', UpdateChannel.major), isFalse);
      expect(offered('1.0.0', UpdateChannel.major), isTrue);
    });

    test('manual never offers anything', () {
      expect(offered('9.0.0', UpdateChannel.manual), isFalse);
    });

    test('pickUpdate returns the newest offered release', () {
      final releases = [
        _release('v0.5.1', []),
        _release('v0.6.0', []),
        _release('v0.6.2', []),
      ];
      expect(pickUpdate(releases, current, UpdateChannel.all)!.tag, 'v0.6.2');
      expect(pickUpdate(releases, current, UpdateChannel.minor)!.tag, 'v0.6.2');
      expect(pickUpdate(releases, current, UpdateChannel.major), isNull);
    });
  });

  group('releases', () {
    test('pre-releases and foreign download links are ignored', () {
      expect(
          UpdateRelease.fromJson({'tag_name': 'v1.0.0', 'prerelease': true}), isNull);
      final foreign = _release('v1.0.0', ['osound-v1.0.0.apk'], host: 'evil.example');
      expect(foreign.assets, isEmpty);
    });

    test('digest is read from GitHub', () {
      final r = _release('v1.0.0', ['osound-v1.0.0.apk']);
      expect(r.assets.single.sha256, 'abcdef');
    });
  });

  group('asset selection', () {
    final release = _release('v0.5.0', [
      'osound-v0.5.0.apk',
      'osound-v0.5.0-arm64-v8a.apk',
      'osound-v0.5.0-armeabi-v7a.apk',
      'osound-v0.5.0-x86_64.apk',
    ]);

    test('picks the APK of the preferred ABI', () {
      expect(pickAsset(release, ['arm64-v8a', 'armeabi-v7a', 'armeabi'])!.name,
          'osound-v0.5.0-arm64-v8a.apk');
      expect(pickAsset(release, ['armeabi-v7a', 'armeabi'])!.name,
          'osound-v0.5.0-armeabi-v7a.apk');
    });

    test('falls back to the universal APK', () {
      expect(pickAsset(release, ['x86'])!.name, 'osound-v0.5.0.apk');
    });

    test('older releases with a single APK still work', () {
      final old = _release('v0.4.0', ['osound-v0.4.0.apk']);
      expect(pickAsset(old, ['arm64-v8a'])!.name, 'osound-v0.4.0.apk');
    });

    test('never picks another architecture', () {
      final splitOnly = _release('v0.5.0', ['osound-v0.5.0-x86_64.apk']);
      expect(pickAsset(splitOnly, ['arm64-v8a']), isNull);
    });
  });

  group('pickIpa', () {
    test('finds the iOS build', () {
      final r = _release('v0.7.0', ['osound-v0.7.0.apk', 'osound-v0.7.0-ios.ipa']);
      expect(pickIpa(r)!.name, 'osound-v0.7.0-ios.ipa');
    });

    test('releases before iOS have none', () {
      expect(pickIpa(_release('v0.6.0', ['osound-v0.6.0.apk'])), isNull);
    });

    test('an IPA is never picked as an APK', () {
      final r = _release('v0.7.0', ['osound-v0.7.0-ios.ipa']);
      expect(pickAsset(r, ['arm64-v8a']), isNull);
    });
  });

  group('iOS signature renewal', () {
    final now = DateTime(2026, 12, 3, 12);

    test('reminds only in the last 2 days', () {
      expect(needsRenewal(now.add(const Duration(days: 5)), now), isFalse);
      expect(needsRenewal(now.add(const Duration(days: 2)), now), isTrue);
      expect(needsRenewal(now.subtract(const Duration(hours: 1)), now), isTrue);
    });

    test('delay label', () {
      final fr = l10nFor('fr'), en = l10nFor('en');
      expect(renewalDelayLabel(now.add(const Duration(days: 5, hours: 3)), now, fr),
          'dans 5 jours');
      expect(renewalDelayLabel(now.add(const Duration(days: 1, hours: 2)), now, fr),
          'dans 1 jour');
      expect(renewalDelayLabel(now.add(const Duration(hours: 20)), now, fr), 'dans 20 h');
      expect(renewalDelayLabel(now.subtract(const Duration(minutes: 1)), now, fr),
          'expirée');
      expect(renewalDelayLabel(now.add(const Duration(days: 5, hours: 3)), now, en),
          'in 5 days');
      expect(renewalDelayLabel(now.add(const Duration(days: 1, hours: 2)), now, en),
          'in 1 day');
    });

    test('refusal codes from the Android check', () {
      final en = l10nFor('en');
      expect(verifyMessage('signature', en), en.verifySignatureMismatch);
      expect(verifyMessage('package:com.example', en),
          'This file isn\'t Osound (com.example)');
      expect(verifyMessage('version:0.1.0', l10nFor('fr')),
          'Version inattendue dans le fichier (0.1.0)');
      expect(verifyMessage('something new', en), 'something new');
    });
  });

  test('release notes become plain text', () {
    expect(plainReleaseNotes('- **Playback**: see [here](https://x)\n`code`'),
        '• Playback: see here\ncode');
  });
}
