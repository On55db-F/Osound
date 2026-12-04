# Contributing to Osound

This guide is for developers. The user-facing presentation of the app is in [README.md](README.md).

The app's user interface is in French; the code, comments and repository documentation are in English.

## ⚠️ Read first: the audio source

The current source goes through **InnerTube**, the internal API of YouTube / YouTube Music.

- **It breaks regularly.** YouTube changes its clients and requires tokens (PoToken) or signatures. The player keeps a visitor session (visitorData and visitor cookies, stored on the device only), first asks PipePipe for the audio on Android (NewPipe extractor through the `osound/extractor` method channel in `MainActivity.kt`, `lib/data/sources/pipepipe/`; tried twice per song), then an Invidious server (public instances from api.invidious.io, or the user's own server: Settings screen, `lib/data/sources/stream_server/`), then tries 5 direct strategies (InnerTube and youtube_explode, several clients) and checks each URL before playing it. Osound then downloads the audio itself in small chunks (`lib/audio/chunked_audio_source.dart`), and every step is recorded in an on-screen diagnostics log (🐞 button on the "Now Playing" screen), kept across crashes along with the reason Android gave for the last stop. Client versions live in `lib/data/sources/innertube/innertube_client.dart`: that's the first place to update if playback fails. The `youtube_explode_dart` fallback (a maintained library) takes over, and updating it is often enough.
- **It goes against YouTube's terms of service.** Fine for a personal project, but the stores (Google Play, App Store) reject this kind of app. Distribution usually goes through GitHub Releases or F-Droid (third-party repository).

That's why **the whole app only depends on the `MusicSource` interface** (`lib/data/sources/music_source.dart`). To plug in another source (Jamendo, Funkwhale, Navidrome/Subsonic, local files…), write a class that implements `search`, `resolveStream`, `related`, then change **one line** in `lib/main.dart`.

---

## Getting started

```bash
flutter pub get
flutter run                      # connected device or emulator
flutter test                     # unit tests
flutter analyze
```

### Android APK

```bash
# Directly installable APK (signed with the debug key)
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk

# Truly UNSIGNED APK (to sign yourself with apksigner, or for F-Droid)
cd android && ./gradlew assembleRelease -Punsigned=true
# -> build/app/outputs/apk/release/app-release-unsigned.apk

# Lighter APKs, one per architecture
flutter build apk --release --split-per-abi
```

### iOS

```bash
# Unsigned build, as GitHub Actions does it (needs a Mac + Xcode)
flutter build ios --release --no-codesign
mkdir -p Payload && cp -R build/ios/iphoneos/Runner.app Payload/
zip -qry osound-ios.ipa Payload
# Install with SideStore / AltStore / Sideloadly (they sign it with the user's
# Apple ID), or open ios/Runner.xcworkspace in Xcode with a signing team.
```

iOS specifics (minimum iOS 15, bundle id `org.osound.osound`):
- `ios/Runner/Info.plist`: `UIBackgroundModes` = `audio` (background playback, lock screen and Control Center controls through audio_service), `NSAllowsLocalNetworking` for just_audio's local proxy only (ATS stays on for the Internet).
- `ios/Runner/AppDelegate.swift` holds the native side of two channels: `org.osound/security` (private screen = blur in the app switcher; iOS can't block screenshots) and `org.osound/updater` (`openUrl` only). It also excludes the app's folders from iCloud/computer backups.
- Updater on iOS: a sideloaded app can't replace itself. The check and the popup are the same as on Android (releases without an `.ipa` are skipped); "Mettre à jour" calls `openSideStore` (`sidestore://install?url=<ipa>`), falling back to the release page when SideStore isn't installed. No download, no `deviceInfo` channel call: the version is `kAppVersion`.
- SideStore source: `tool/make_sidestore_source.py` writes `osound-sidestore.json` (AltStore source v2 format, plus legacy top-level fields) in the iOS job; it is attached to each release, so `releases/latest/download/osound-sidestore.json` is a stable source address. Its `version` must equal the app's `CFBundleShortVersionString` (the pubspec version) and `bundleIdentifier` must stay `org.osound.osound`.
- Signature expiry (iOS): `signatureExpiry` on `org.osound/updater` reads `ExpirationDate` from the app's `embedded.mobileprovision` (null without a profile, e.g. TrollStore). The app shows it in Settings → Mises à jour and warns at startup within 2 days (`needsRenewal`, `kRenewalReminder` in update_models.dart); `openSideStore` with action `open` launches SideStore.
- Diagnostics: the "last exit reason" report is Android-only.

### Computers (Windows, Linux, macOS)

```bash
flutter build windows --release   # -> build/windows/x64/runner/Release/
flutter build linux --release     # -> build/linux/x64/release/bundle/
flutter build macos --release     # -> build/macos/Build/Products/Release/Osound.app
```

Linux build machine needs: `clang cmake ninja-build pkg-config libgtk-3-dev libmpv-dev` (Debian/Ubuntu names). The AppImage is made by `tool/make_appimage.sh <version> dist` (needs `linuxdeploy` and `linuxdeploy-plugin-appimage` in `PATH`; see the `linux` job of the workflow). Windows packaging: `windows/packaging/osound.iss` (Inno Setup 6). macOS: `.dmg` made with `hdiutil` in the workflow.

Desktop specifics (all in `lib/core/desktop.dart` unless noted):
- **Player**: just_audio has no native player on Windows/Linux; `just_audio_media_kit` puts libmpv behind the same `AudioPlayer` API (`initDesktop()`, before any player is created). libmpv is bundled by `media_kit_libs_windows_audio` on Windows; on Linux it comes from the build machine's `libmpv` and is copied into the AppImage. macOS keeps just_audio's AVPlayer (no WebM/Opus, like iOS; `allowWebm` in main.dart). `linux/CMakeLists.txt` links mimalloc, as media_kit recommends.
- **System media controls**: audio_service platform implementations `audio_service_win` (SMTC: media overlay + media keys) and `audio_service_mpris` (Linux MPRIS, needs the session D-Bus; without one, `NoOpAudioService` is used so the app still starts). macOS Now Playing is built into audio_service. On computers `androidNotificationChannelId/Name` are `Osound`: the MPRIS bus name / identity and the SMTC app id come from them.
- **Window**: `window_manager` (0.5.x, the stable API; 0.7 is a rewrite). Launch size fits the screen (`_launchSize`). The close button is intercepted (`setPreventClose`) and follows the close behavior in `providers/app_close_provider.dart` (`_DesktopWindow`): minimize/hide = "out of sight" for `AppCloseController`, instead of the app lifecycle (which also reports a merely covered window). macOS: `applicationShouldTerminateAfterLastWindowClosed` is false and `applicationShouldHandleReopen` shows the hidden window again (`macos/Runner/AppDelegate.swift`).
- **Storage**: Hive goes to the app support folder (`%APPDATA%\On55db\Osound\osound`, `~/.local/share/org.osound.osound/osound`, the macOS container), not to Documents.
- **Updater**: same check as phones; no in-app install (`canInstallInApp` false): "Download" opens the release page with `url_launcher`. The release assets of computers are ignored by `pickAsset`/`pickIpa`.
- **Sharing**: Windows and Linux have no share sheet for apps: "Copy as text" uses the clipboard, files go through "Save to a file". macOS uses the share sheet.
- **macOS sandbox** (`macos/Runner/*.entitlements`): network client, network server (just_audio's local proxy on 127.0.0.1), user-selected files. Ad hoc signed ("Sign to Run Locally"), not notarized: users approve it once in Privacy & Security.
- **Icons**: `python3 tool/make_logo.py desktop` writes the macOS, Windows and Linux icons from the same logo geometry.
- Not on computers: equalizer (`EqualizerScreen.supported` is Android-only), private screen (`privateScreenSupported`), last exit reason report.

---

## Branches and releases

- Work happens on the `dev` branch. Changes go to the `test` branch through a pull request from `dev`, then reach `main` through a pull request from `test`, both reviewed and merged by the maintainer.
- On each push to `main`, GitHub Actions (`.github/workflows/build-apk.yml`) builds, from the same commit: the Android APKs (Ubuntu runner), the unsigned iOS `.ipa` (macOS 15 Intel runner), the Windows installer and portable zip (Windows runner), the Linux AppImage (Ubuntu 22.04 runner, the oldest, so the AppImage runs on older glibc) and the macOS `.dmg` (macOS 15 Intel runner, universal app). A new version's release `vX.Y.Z` gets all of them, and is published only if every build succeeds, so all platforms always ship together. Asset names: `osound-vX.Y.Z[-<abi>].apk`, `osound-vX.Y.Z-ios.ipa`, `osound-ios.ipa` (same file, fixed name for the install page), `osound-sidestore.json`, `osound-vX.Y.Z-windows-setup.exe`, `osound-vX.Y.Z-windows-portable.zip`, `osound-vX.Y.Z-linux-x86_64.AppImage`, `osound-vX.Y.Z-macos.dmg`.
- Install page: `docs/index.html`, served by GitHub Pages (Settings → Pages → Deploy from a branch → `main`, folder `/docs`) at https://on55db-f.github.io/Osound/. Static, no external script; the `sidestore://` buttons only work there (GitHub strips them from Markdown).
- Running the workflow by hand on `dev` (Actions → Build apps → Run workflow) builds everything as artifacts, without a release.

## Built-in updater

`lib/data/update/` (Dart) and `android/app/src/main/kotlin/org/osound/osound/Updater.kt` (native).

- **When**: once per launch, 3 s after the first screen (`AppShell`), never while the app runs. In "Manuel" mode, no request at all.
- **Channels** (Settings): `all` = any newer release (default); `minor` = only when MAJOR or MINOR goes up (skips patches); `major` = only when MAJOR goes up; `manual` = the button opens the GitHub releases page.
- **Source**: `api.github.com/repos/On55db-F/Osound/releases`, drafts and pre-releases ignored. Asset URLs must be under `github.com/On55db-F/Osound/releases/download/`.
- **Asset choice**: `osound-vX.Y.Z-<abi>.apk` for the first ABI in `Build.SUPPORTED_ABIS` that has one, otherwise the universal `osound-vX.Y.Z.apk`.
- **Checks before installing** (native): SHA-256 against GitHub's asset `digest`, package name, version name, and the APK's signing certificates must equal the installed app's. Android enforces the signature too.
- **Install**: `PackageInstaller` session (needs `REQUEST_INSTALL_PACKAGES` and the user's "install unknown apps" permission); Android shows its own confirmation and keeps the app data.
- **Cleanup**: the APK is deleted once copied into the install session; at each launch the `cache/updates/` folder and unfinished install sessions are removed.

## Release signing key

Every release must be signed with **the same key**: Android only installs an update signed with the key of the installed app. The key is never in the repository; GitHub Actions reads it from 4 repository secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `OSOUND_KEYSTORE_BASE64` | the `.jks` keystore file, base64-encoded |
| `OSOUND_KEYSTORE_PASSWORD` | keystore password |
| `OSOUND_KEY_ALIAS` | key alias (e.g. `osound`) |
| `OSOUND_KEY_PASSWORD` | key password |

Create the key once (keytool ships with any JDK and with Android Studio):

```bash
keytool -genkeypair -v -keystore osound-release.jks -alias osound \
  -keyalg RSA -keysize 4096 -validity 36500 -dname "CN=Osound"
base64 -w0 osound-release.jks > osound-release.jks.b64   # macOS: base64 -i osound-release.jks
```

Keep `osound-release.jks` and its passwords in a safe place (password manager + an offline copy): **if the key is lost, no update can ever be installed over the existing app again.** Without the secrets, the workflow still builds APKs (debug key) but publishes no release.

Locally, the same variables (`OSOUND_KEYSTORE_PATH`, `OSOUND_KEYSTORE_PASSWORD`, `OSOUND_KEY_ALIAS`, `OSOUND_KEY_PASSWORD`) make `flutter build apk --release` use the release key.

## Versioning

The version follows `MAJOR.MINOR.PATCH` and lives in `pubspec.yaml`.

| Type | Example | When |
|---|---|---|
| Major | `1.4.2` → `2.0.0` | big overhaul, breaking change |
| Minor | `1.4.2` → `1.5.0` | new features |
| Patch | `1.4.2` → `1.4.3` | fixes, small tweaks |

```bash
./tool/version.sh patch       # or minor, major; with no argument: prints the version
# describe the changes in CHANGELOG.md, then commit on dev, open a PR dev -> test, then test -> main
```

A `vX.Y.Z` release (with the universal `osound-vX.Y.Z.apk`, the per-ABI `osound-vX.Y.Z-arm64-v8a.apk`, `-armeabi-v7a.apk`, `-x86_64.apk`, and the CHANGELOG notes) is only published from `main`, when the release signing key is set, and if that version has no release yet: without a version bump, the APK is still available as a build artifact, but no new release is created. The Android build number (`versionCode`) is the GitHub Actions run number, so it always increases; it is the same for every APK of a build (`-P force-version-code-ignoring-abi=true`), so any of them can update any other.

## Architecture

```
lib/
├── main.dart                         Launch screen first, then setup (Hive, audio session, cache, source, AudioService)
├── app.dart                          MaterialApp + theme + language + reduced motion
├── core/
│   ├── app_close.dart                Close behavior: stop after 5 min idle in the background, on window close, or on leaving the screen
│   ├── constants.dart                Switches (audio offload, debounce…)
│   ├── diagnostics.dart              In-memory playback diagnostics log
│   ├── errors.dart                   Typed errors + user-facing messages (translated)
│   ├── motion.dart                   Animation durations + reduced motion
│   ├── system_sound.dart             Opens Android's sound settings (hearing protection)
│   └── theme.dart                    Dark theme (OLED)
├── data/
│   ├── models/track.dart             Track model (+ MediaItem / Hive Map conversion)
│   ├── backup/library_backup.dart    Library backup file (osound-library format), validated on read
│   ├── sharing/playlist_share.dart   Shared playlist: file (backup format) and text code (osound:pl1:)
│   ├── import/
│   │   ├── imported_playlist.dart    Playlist from outside: entries with a track, or title/artist to find
│   │   ├── playlist_file_parsers.dart  CSV/TSV, JSON, M3U, Apple Music XML, plain lines (untrusted input)
│   │   ├── playlist_links.dart       Public links: YouTube Music, Deezer API, Spotify embed, Apple Music page
│   │   └── track_matcher.dart        Finds each song with MusicSource.search (score, 3 at a time, cancel)
│   ├── local/
│   │   ├── local_library.dart        Songs from the phone: copies in app storage, Hive box local_tracks
│   │   └── audio_tags.dart           Minimal ID3 / Vorbis comment / MP4 tag readers
│   ├── sources/
│   │   ├── music_source.dart         ★ Audio source interface (decoupling point)
│   │   ├── innertube/
│   │   │   ├── innertube_client.dart     HTTP (Dio): timeouts, retries, parsing in an isolate
│   │   │   ├── innertube_parser.dart     Robust JSON parsers (recursive search)
│   │   │   └── innertube_music_source.dart  Search, radio, stream resolution + fallbacks
│   │   ├── pipepipe/
│   │   │   └── pipepipe_source.dart      PipePipe (NewPipe extractor, Android) over a method channel
│   │   └── stream_server/
│   │       ├── stream_server_client.dart  Invidious API client (audio streams)
│   │       └── instance_directory.dart    Public Invidious instance list, fetched dynamically
│   ├── settings/
│   │   ├── app_settings.dart         User settings, validated on read (unknown values -> defaults)
│   │   └── settings_presets.dart     Ready-made and custom presets, osound-presets.json format
│   ├── update/                       Built-in updater: release check, APK choice, download
│   ├── repositories/library_repository.dart  Favorites, recents, playlists (Hive CE)
│   └── cache/
│       ├── audio_cache.dart          On-disk cache of played tracks (LRU, 128 MB to 2 GB, 512 MB default)
│       ├── stream_url_store.dart     Resolved stream URLs kept until they expire
│       └── loudness_store.dart       Loudness of played tracks (normalization of disk replays)
├── l10n/                             Translations: app_<code>.arb + generated AppLocalizations, l10n.dart helpers
├── audio/
│   ├── osound_audio_handler.dart     ★ BaseAudioHandler: queue, shuffle/repeat, OS, errors, retries
│   ├── chunked_audio_source.dart     Chunked audio download fed to the player (also times it for Automatic quality)
│   ├── audio_quality.dart            Quality choices, format picking by bitrate, download speed estimate
│   └── sound_settings.dart           Normalization, equalizer curves, limiter: the gain math
├── providers/                        Riverpod (player state, library, lifecycle)
└── ui/
    ├── splash/                       Launch screen (OsoundBoot) and the logo drawn in code
    ├── language/language_screen.dart First-launch language choice
    ├── shell/app_shell.dart          4 tabs (PageView, swipe) + nested Navigators + persistent mini-player
    ├── shell/tab_scroll.dart         Each tab's main scroll controller (tap the tab -> back to top)
    ├── home/home_screen.dart         Home: recents, recommendations
    ├── search/search_screen.dart     Search (debounce)
    ├── library/                      Favorites, On this phone, playlists, share menu, import screen
    ├── player/                       Now Playing, mini-player, controls, queue, diagnostics
    ├── settings/                     Settings: main screen (basic / advanced), audio source,
    │                                 updates, "Your data", security, equalizer, volume limiter,
    │                                 presets (export / import), library backup / restore
    ├── update/update_dialog.dart     Update popup: patch notes, download, install
    └── widgets/                      Artwork (cache), track row, async states, one-shot animations,
                                      sheets that open from the tapped button
```

**Playback flow**: the UI calls `PlayerController` (provider) → `OsoundAudioHandler` → (file in the disk cache? otherwise `MusicSource.resolveStream`) → `ChunkedAudioSource` → `just_audio`. If a stream stalls, the handler retries with another strategy (up to 3 attempts, the last one with direct playback by the native player). State flows back to the OS (lock screen, Bluetooth) and to the UI through audio_service's `playbackState` / `mediaItem` / `queue` streams, exposed by Riverpod providers.

---

## Battery and performance choices

| Choice | Effect |
|---|---|
| On-demand URL resolution + prefetch of the next track only | No burst of requests when starting a playlist |
| Chunked download (512 KB Range requests) | Bounded requests that YouTube doesn't throttle, few wake-ups |
| Disk cache written during the chunked download | A track played to the end is replayed (loop, seek back, later plays) with no network |
| Head of the next track prefetched after the current download ends | Next track starts from disk, in the same radio burst |
| One shared HTTP connection pool (`lib/core/http.dart`) | The connection used to check a URL is reused for the audio: no extra TLS handshake |
| Start and end of a stream checked in parallel | One network round trip less before the first sound |
| Public instance list refreshed in the background | Playback never waits for the list download |
| Whole track downloaded to disk in one burst (then 1 MB chunks after the first 512 KB) | The radio works a few seconds per track and sleeps for the rest |
| Resolved stream URLs kept on the device (`streams` Hive box, until they expire) | A recent track starts with no lookup after the app was closed |
| Hidden tabs' animations paused (`TickerMode`) | No frames computed for what isn't on screen |
| Diagnostics log: file kept open, no fsync per line, `debugPrint` off in release | Less storage I/O and no logcat work |
| Startup: storage, audio session and cache opened in parallel | Faster launch |
| Artwork disk cache of 2000 images (60 days) | Thumbnails aren't downloaded again |
| History not rewritten when the same track repeats | No disk write or home rebuild per loop |
| ExoPlayer buffer of 60 to 180 s | The network works in bursts then goes back to sleep |
| Android audio offload (DSP), currently disabled | Decoding off the CPU with the screen off (`kEnableAndroidAudioOffload` in `constants.dart`) |
| AAC/MP4 preferred (High quality by default; Automatic never goes above High) | Near-universal hardware decoding, iOS compatible |
| Close behavior: stop after 5 min in the background with nothing playing (one Dart `Timer`, armed only in that state) | The app doesn't linger in memory; no polling |
| Normalization and limiter through the player volume; Android audio effects only attached when normalization or the equalizer is on at launch | No DSP work when nothing needs it |
| Automatic quality measured on the downloads that happen anyway | No speed test, no extra request |
| `androidStopForegroundOnPause` | When paused, no more foreground service or wake lock |
| Playback position as `autoDispose` + cut in the background | No Dart timer when the UI isn't visible |
| Riverpod `select` + small `ConsumerWidget`s | Only the progress bar rebuilds during playback |
| JSON parsing in an isolate | No UI jank while searching |
| Images decoded at display size (`memCacheWidth`) | Less RAM and GPU |
| No full-screen blur (`BackdropFilter`) | Animated gradient instead, much cheaper |
| Near-black dark theme | Pixels switched off on OLED screens |
| Riverpod automatic retry disabled | No request loops when offline |

---

## Privacy

- No analytics, crash reporting or advertising SDK.
- `AD_ID` permission explicitly removed from the manifest.
- Favorites, history and playlists stay on the device (Hive). `allowBackup=false`, `fullBackupContent=false` and `data_extraction_rules.xml` (Android 12+): no cloud backup and no device-to-device transfer.
- The "Your data" screen (`lib/ui/settings/your_data_screen.dart`) lists every storage and every server the app talks to. **Keep it in sync** (in the four `.arb` files) when adding a storage location or a network destination.
- The playback diagnostics log stays on the phone (in memory and in a small file in the app's private storage, so it survives a crash) and is never sent.
- The only network requests: the music source and artwork, YouTube itself for the audio through PipePipe (Android), the public instance list (api.invidious.io), the Invidious server used for audio (configurable in Settings, can be turned off), and once per launch the GitHub releases API of the official repository for updates (off in "Manuel" mode).

---

## Settings and security layer

- `AppSettings` reads every value defensively: an unknown, corrupted or out-of-range value falls back to its default; numeric settings only accept a fixed set of choices (setters throw otherwise).
- Settings take effect immediately (no restart): the screen updates `AudioCache.maxBytes`, `LibraryRepository.recordHistory` / `maxRecents`, `OsoundAudioHandler.prefetchNextHead`, and `InnerTubeMusicSource.setRememberSession`; sound, close behavior and quality go through `lib/providers/settings_apply.dart`. `main.dart` applies the stored values at startup. One exception: Android's audio effects are attached to the player at launch only when normalization or the equalizer is on (`attachEffects`); turning the equalizer on when both were off asks for a restart.
- Presets (`settings_presets.dart`): a preset never contains the language, audio source, history, privacy or update settings. Imported files are untrusted: 64 KB max, `format`/`version` checked, every value checked against the allowed set, unknown keys ignored. Ready-made presets don't touch the limiter (hearing safety) or the equalizer curve.

## Sound (1.0.0)

- **Audio quality** (`audio_quality.dart`): Max / High / Medium / Low pick a format by the bitrate the source reports (target 128 / 70 / 48 kbit/s, +20 % margin; AAC preferred at nearly equal bitrate). WebM/Opus only on Android (`allowWebm`), never for High. Automatic maps the download speed measured by `ChunkedAudioSource` (`NetworkSpeed`, moving average, ignored after 10 min) to Low / Medium / High. Changing the quality clears the resolved stream URLs (`MusicSource.forgetResolvedStreams`); files already in the disk cache keep their quality.
- **Normalization** (`sound_settings.dart`): YouTube's `loudnessDb` (per format, or `playerConfig.audioConfig.loudnessDb`) is read by the InnerTube parser, kept with the stream URL and in the `loudness` Hive box. Gain = −loudness, clamped to −15…+6 dB; unknown loudness (Invidious and PipePipe, which don't pass it on) gets `kUnknownLoudnessGainDb` (−5 dB). Cuts use `AudioPlayer.setVolume`; boosts use `AndroidLoudnessEnhancer` (Android only).
- **Equalizer**: `AndroidEqualizer` (just_audio `AudioPipeline`). Curves are (Hz, dB) points interpolated on a log scale onto the phone's bands, so a curve works on any phone. just_audio has no audio effects on iOS: the screen says so.
- **Limiter**: a ceiling in dBFS. Normalization gain + the biggest equalizer boost are scaled so the peak stays at or below it (`computeOutputGain`); the loudness enhancer is never on while the limiter is. It doesn't (and can't) measure dB SPL. The screen links to Android's sound settings (sound dose / hearing protection, Android 14+ on supported phones) through the `org.osound/system` channel, and explains iOS Headphone Safety.
- Server addresses (`normalizeServerUrl`): HTTPS only, plain HTTP only for local network hosts (`isLocalHost`), no credentials, query, fragment or whitespace, 512 characters max.
- Private screen: `FLAG_SECURE` through the `org.osound/security` channel (`lib/core/security.dart`, `MainActivity.kt`), off by default.
- Clearing the audio cache keeps the track being played and downloads in progress (`.part` / `.mime`).
- The version shown at the bottom of Settings is `lib/core/app_version.dart`, kept in sync by `./tool/version.sh` (checked by `test/app_version_test.dart`).

## Languages

- English (template and fallback), French, Spanish and German, with `flutter gen-l10n`: the texts are in `lib/l10n/app_en.arb`, `app_fr.arb`, `app_es.arb`, `app_de.arb`; `l10n.yaml` holds the settings. The generated `lib/l10n/app_localizations*.dart` files are committed; `flutter pub get` / `flutter run` / `flutter build` regenerate them (`generate: true` in `pubspec.yaml`), or run `flutter gen-l10n`.
- To add or change a text: add the key to `app_en.arb` (with `placeholders` metadata when it takes values) and to the three other files, then use `context.l10n.myKey` in a widget. Plurals use ICU `one{…} other{…}` (not `=1`: French uses the singular for 0).
- Code outside the widget tree (player errors, updater) uses `currentL10n`, kept in sync with the chosen language by `app.dart` and `languageProvider`.
- The choice is `AppSettings.language` (null until the first-launch screen, `lib/ui/language/language_screen.dart`). `resetPreferences` keeps it. Until a language is picked, the phone's language is used when supported (`deviceLanguage()`), English otherwise.
- Material's own texts (dialogs, date formats) come from `GlobalMaterialLocalizations.delegates` of `material_ui`.
- The 🐞 diagnostics log and technical error details stay in French on purpose: they go into bug reports read by the maintainer.
- To add a language: a new `app_<code>.arb`, its code in `kLanguageNames` (`lib/l10n/l10n.dart`) and `AppSettings.supportedLanguages`; a test checks the three lists match.

## Launch screen, logo and animations

- Startup: the native launch screen (Android `res/drawable*/launch_background.xml`, `res/values-v31/styles.xml` for the Android 12+ splash API; iOS `Base.lproj/LaunchScreen.storyboard`) shows the logo at 96 dp/pt in the center of the dark background. `main()` then calls `runApp(OsoundBoot(...))` right away: Flutter's first frame is `SplashScreen` (same logo at the same place, plus "By On55db" and the version), and the setup (`_start` in `main.dart`: Hive, audio session, cache, source, AudioService) runs while it is shown. The app is built under the splash, which fades out; minimum time on screen: `kSplashMinVisible` (350 ms from the first frame).
- Logo: one geometry, three places: `lib/ui/splash/osound_logo.dart` (drawn in code), `res/drawable/ic_osound_mark.xml` / `ic_osound_splash.xml` / `ic_launcher_foreground.xml` (Android vectors) and `tool/make_logo.py` (Pillow), which writes the bitmaps: Android legacy launcher icons, iOS app icons and the iOS `LaunchImage`. Change the geometry in all three, then run `python3 tool/make_logo.py`.
- Animations: durations in `lib/core/motion.dart`. Every animation is one-shot (no repeating controller), and hidden tabs run with `TickerMode` off. Tap feedback (1.1.0) uses `OneShotOnChange` (`lib/ui/widgets/one_shot.dart`: runs once when a value changes, then its controller is idle) and Flutter's built-in `AnimatedIcons.play_pause`; sheets opened from a button go through `showAnchoredSheet` (`anchored_sheet.dart`), which reuses the sheet route's own animation. Drags (full player, mini player) move a `Transform` driven by a `ValueNotifier`: the content under it is not rebuilt per frame. Use `context.motion(duration)`, which returns zero when animations are reduced: the system setting or the app's "Reduce animations" setting (`reduceMotionProvider`, applied to `MediaQuery.disableAnimations` in `app.dart`).

## Navigation (1.1.0)

- `AppShell` holds a `PageView` of 4 tabs, each a nested `Navigator` wrapped in a keep-alive. The PageView only builds the visible tab (and its neighbor during a swipe); kept-alive tabs are not rebuilt while hidden and run with `TickerMode` off. Tapping a tab uses `jumpToPage` + a short fade, so far tabs are not built on the way.
- Swiping between tabs is only allowed on a tab's first screen (`_DepthObserver` counts the pages in each tab's Navigator): inside a sub-screen, horizontal gestures belong to its sliders and lists.
- Tab root screens use `TabScroll.maybeOf(context)` as their main list's controller. Tapping the current tab pops to its first screen, then scrolls that controller back to the top.

## Library backup (1.1.0)

- Format `osound-library`, version 1, written by `encodeBackup` and read by `decodeBackup` (`lib/data/backup/library_backup.dart`; the format is described at the top of that file). Every section is optional, so a shared playlist or an import from another app can use the same file with only `playlists`. Readers ignore unknown keys; bump `version` only for changes older readers can't handle.
- Restoring merges (`LibraryRepository.restore`): nothing is deleted. Settings (`BackupSettings`) are applied first, then pushed to the running app with `applyAllSettings`, so the history rules from the file decide whether the history is restored.
- Hardening: 16 MB max, tracks and names cleaned (control characters, lengths), https-only artwork, capped counts, settings from their allowed sets only (`normalizeServerUrl` for a manual server; manual mode is skipped without a valid server).

## Sharing, import and local player (1.2.0)

- **Sharing** (`lib/data/sharing/playlist_share.dart`, UI in `ui/library/playlist_share_actions.dart`): the file is the backup format with only `playlists` (older versions can restore it). The text is a readable list plus one line `osound:pl1:<base64url(gzip(json))>` that `decodeShareCode` finds anywhere in pasted text. Songs with a `local:` id are shared without id (title, artist, album, duration) so the receiver finds them through the search; artwork URLs are left out of the code and rebuilt from the YouTube id. The system share sheet comes from `share_plus` (no permission).
- **Import** (`lib/data/import/`, UI in `ui/library/import_playlist_screen.dart`): everything becomes an `ImportedPlaylist` of `ImportEntry`s; an entry either has a `Track` already (Osound shares, YouTube links) or only text, which `TrackMatcher` turns into a track with one `MusicSource.search` per song (best result over a score threshold, words compared without accents or "(feat. …)", "- Remastered" tags, duration gap and karaoke/cover/loop versions penalized; never more than 3 searches at once; cancelled when the screen closes). Files are parsed in an isolate. Links are read once, only from the service in the link, after a confirmation dialog: YouTube via InnerTube `browse` (`MusicSource.playlist`), Deezer via its public API (`api.deezer.com`), Spotify via the public embed page (`__NEXT_DATA__`, first 100 songs), Apple Music via the playlist page's `serialized-server-data`. Only public pages, no sign-in, nothing bypassed. Page parsers are pure functions with tests; if a site changes its page, fix the parser and its test.
- **Local player** (`lib/data/local/local_library.dart`): files picked with `FilePicker.pickFiles(type: FileType.audio)` (SAF on Android, the Files picker on iOS; no permission), copied once to `<app support>/local_music/<random>.<ext>` (the only way to keep access on both systems), tags read from the copy, stored in the Hive box `local_tracks`. Ids are `local:<random>.<ext>`; `fileFor` only accepts that shape. The audio handler plays them with `AudioSource.file` and skips everything network (resolution, disk cache, prefetch, retries); the recommendations ignore them. Removing one deletes Osound's copy and `LibraryRepository.forgetTrack` takes it out of favorites, playlists and history. iOS only accepts formats AVPlayer plays (no Ogg/Opus).

## What has been verified

- `flutter analyze`: no issues.
- `flutter test`: 155 tests pass (presets and backups with themes, infinite play and transitions (photo themes left out); servers without audio set aside; themes: contrast checks, colors taken from a picture, theme and transition settings; the chunked download against servers that ignore partial requests, cut answers or send web pages; playlist sharing (text code and file, local songs shared by name only), imports from CSV, Apple Music text and XML, Spotify account data, JSON, M3U and plain lines, hostile import files, Deezer / Spotify / Apple Music page parsers, link recognition, song matching (versions, durations, swapped lines, cancel), audio tag readers, the local songs library (copy, duplicates, formats per platform, removal), library backup format, restore merge and hostile backup files, one-shot animations, audio quality picking, Automatic thresholds, normalization and limiter math, equalizer curves, presets and their file format (including hostile files), close behavior timing, InnerTube parsers and model on synthetic JSON responses mimicking the real structure, the chunked download and its disk cache against a local HTTP server, Invidious parsers, request sharing, the updater's version channels and APK choice, settings validation and reset, cache clearing, the Settings screens in basic and advanced mode, the launch screen, and the languages: setting, plurals, sizes, first-launch screen, Settings in English).
- The release APK builds on GitHub Actions.

Playback and the built-in updater have been tested on a real Android phone. The iOS app builds on GitHub Actions and is released with the Android one (no longer a pre-release since 1.9.0).

## Ideas for later

- Synced lyrics through [LRCLIB](https://lrclib.net) (free and open API, LRC format).
- Audio offload (DSP) as an advanced setting once validated on devices.
- Explicit offline download (whole playlist).
- A 2nd `MusicSource` implementation to stop depending on YouTube.
