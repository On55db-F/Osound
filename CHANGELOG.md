# Changelog

Format: `MAJOR.MINOR.PATCH`
- **Major** (`1.0.0`): big overhaul or breaking change.
- **Minor** (`0.1.0`): new features.
- **Patch** (`0.0.1`): fixes and small tweaks.

To bump the version: `./tool/version.sh major|minor|patch`.
Each version merged into `main` produces a `vX.Y.Z` release with the Android APKs, the iOS `.ipa` and the computer versions (Windows, Linux, macOS).

## [2.1.0] - 2026-12-04

PipePipe for the sound on Android (thanks to an external contributor), Piped removed, and the same look on every platform.

- **PipePipe** (contributed by an external contributor): on Android, the sound is now found first by the PipePipe extractors (based on NewPipe Extractor), right on the phone. It is the new default audio source, shown as "Recommended" in Settings → Audio source.
- **Invidious only as a fallback**: in the PipePipe mode, the public Invidious instances are only used once PipePipe failed twice for a song. On iPhone and computers, where PipePipe isn't available, the Invidious instances are used directly.
- **Search, artwork and song details from YouTube Music, as before**: PipePipe is only used for the sound. Its artwork was sometimes pixelated or wrong, so search, radios, playlists and covers stay on YouTube Music. The "Off" mode searches again (it returned nothing since the PipePipe integration).
- **Piped removed**: no public Piped instance could play anything any more. The public list now only holds Invidious instances, and "My server" accepts an Invidious instance.
- **Settings → Audio source**: PipePipe (recommended) first, then "Automatic classic" (secondary, public Invidious instances), "My server" and "Off". Labels translated in English, French, Spanish and German, and no more doubled parentheses ("PipePipe (Automatic (public instances))").
- **Same look on every platform**: iPhone, Mac, Windows and Linux now look like the Android version: the Roboto font is bundled, Android page transitions (the iPhone keeps its swipe from the edge to go back), Android spacing instead of the tighter computer one, Android scrolling (no bounce), and on computers the mouse can drag like a finger (swipe between tabs, close the player).
- **Windows: Osound no longer closes right away on PCs without the Visual C++ runtime**: the needed Microsoft DLLs (msvcp140, vcruntime140, vcruntime140_1) are now shipped with the installer and the portable version.
- **No more "update available" for the version already installed**: 2.0.2 still said 2.0.1 inside the app, so it kept offering 2.0.2.
- **Branches**: work goes from `dev` to a new `test` branch, then to `main`. Pushes to `test` build every app (as downloads in GitHub Actions, no release).
- **Code**: comments that were in French are now in English, and the generated `FULL_CODE.md` is gone.

## [2.0.1] - 2026-12-04

Clearer behavior when every playback server is blocked, a fix for the fast-skip guard, and OnoOS on the roadmap.

- **What was wrong on computers (and phones)**: nothing specific to Windows, Linux or macOS. On 2026-12-04 the public servers were all failing at the same time: the only Invidious server with an open API answered "403 forbidden" to every song, the Piped servers that still answer said YouTube blocks them ("SignInConfirmNotBotException"), the others were unreachable or gone, and YouTube asked for a bot check on direct requests. The same answers come from any network, not only from the computer versions.
- **Blocked servers are set aside**: an instance that answers 401/403 to its API, or says YouTube blocks it (bot check), is now set aside for a while like a server that is down, instead of being tried first again for every song. The next songs try other servers.
- **More servers tried when the first ones are down**: when the three servers tried for a song are all down, up to three more are tried before giving up on that song.
- **Stops with a clear message when no server works**: when every public server tried is down and YouTube blocks direct playback, Osound stops on the current song with "No playback server is answering right now…" (in all four languages) instead of failing three songs in a row through the queue. Play or skip tries again, with the servers that came back.
- **Fast-skip guard fixed**: leaving a song that failed to load no longer counts as a quick skip, and the "let this song play 10 s" lock no longer stays on a song that can't play (before, every skip was refused until another song played).
- **"YouTube blocks playback" message** only when YouTube itself refused; an instance's 403 no longer triggers it.
- **OnoOS on the roadmap and in the README**: Osound will be natively compatible with OnoOS, with an optional checkbox (unticked by default) in the OnoOS installer to install Osound with the system.

## [2.0.0] - 2026-12-04

Osound on computers: Windows, Linux and macOS, built and published in the same release as Android and iOS.

- **Same app, same features**: search, library, playlists, queue, infinite play, crossfade and fades, themes, volume normalization, volume limiter, local songs, playlist import and sharing, presets and every setting. The equalizer stays Android-only for now (the computer players don't apply audio effects yet); its screen says so.
- **Move your library** between a phone and a computer with the backup file (Settings → Library): same file format on every platform. Preset files work everywhere too.
- **System media controls and media keys**: Windows media overlay and keyboard media keys, Linux MPRIS (the desktop's media widget, media keys, `playerctl`), macOS Now Playing (Control Center, menu bar, media keys).
- **Close behavior** (Settings → Battery → In the background) applies to the window: by default, closing the window while music plays minimizes it (hides it on macOS; the Dock icon brings it back) and the music goes on, and closing it with nothing playing quits Osound; "Stop when its window is closed" quits on close, music included; "Stop as soon as it leaves the screen" also stops when the window is minimized.
- **Player**: libmpv on Windows and Linux (bundled with the app), so Opus/WebM streams are accepted there too; macOS uses the system player, like iOS.
- **Downloads** in every release: Windows installer (for your user only, no administrator rights) and portable `.zip`; Linux AppImage; macOS `.dmg` (Apple Silicon and Intel), not signed by Apple. The README explains how to install each one, including how to open the unsigned macOS app the first time.
- **Updates on computers**: Osound checks for a new version at launch like on phones; "Download" opens the release page, where you take the file for your system and install it over the current version (your library and settings are kept). The app never replaces itself on a computer.
- **Sharing on Windows and Linux**: "Copy as text" copies the playlist and its code (no share sheet there); "Save to a file" saves the playlist file. macOS keeps the system share sheet.
- Texts that said "phone" now say "device" where they apply to computers too, in all four languages.
- Window: opens at a phone-like size that fits the screen, and can be resized or maximized.

## [1.9.1] - 2026-12-04

Last fixes before 2.0.0: a guard against quick skips, themes in presets and backups, and the roadmap after 2.0.0.

- **Public servers rechecked** (uptime.invidious.io, the Invidious list and every public Piped instance): today only one Invidious server serves audio to apps, and the Piped servers that answer have no audio (YouTube blocks them). No new reliable server to add; the lists still update by themselves every 24 hours, so new servers are picked up when they appear.
  - A server that answers but has no audio stream at all is now set aside for a while, like an unreachable one, instead of being tried again on every song.
- **Fast-skip guard**: three skips in a row each less than 5 s into the song ask, in a small message, to let the current song play at least 10 s before skipping again. It only applies when fewer than two servers are working (with several servers, the next song simply comes from another one), and never to songs already on the phone (local files, songs saved in the cache). Previous, next and picking a song in the queue are covered. This avoids being rejected by the servers when skipping very fast.
- **Presets and backups**: the theme, infinite play and transitions are now saved in custom presets, preset files and backup files. Only themes that come with Osound: a theme with your own photo is never written to a file (your photo stays on the phone); another theme is saved without mentioning the photo. Files from older versions still import.
- **Roadmap**: features planned after 2.0.0 (lyrics, sleep timer, offline downloads, Wi-Fi-only smart cache, local listening statistics, smart playlists, SponsorBlock, metadata editor, music recognition, deep links, artist merge, duplicates and dead links, app lock and incognito mode, backup encryption, phone as a remote, pitch and speed, car mode; podcast speed, skip silence and voice boost; peer-to-peer Jam), all under the Osound policy: privacy, security, performance and battery.
- Tests: themes, infinite play and transitions in preset and backup files (photo themes left out, unknown pictures refused), servers without audio set aside, count of working servers.

## [1.9.0] - 2026-12-04

Playback that never stops and flows from one song to the next, themes, a playback fix, and the iOS version out of pre-release. Next is 2.0.0, with the desktop versions.

- **Playback fix**: some public servers ignore partial requests (they answer "200" with the whole file, or cut every answer after ~22 KB) or send a web page (bot protection) instead of the audio. Osound used to take those bytes for the song: "Source error", a broken start of the song kept in the disk cache, then three failures in a row.
  - Answers from such servers are now read correctly (the bytes before the position asked are skipped), short answers are kept and continued, and a web page stops the download at once.
  - The first bytes of the audio are checked: a page is never played nor kept on disk, and broken copies saved by older versions are thrown away.
  - A server whose stream could not be played goes last for that song (or is set aside for a while if it sent a page), so the next attempt uses another server instead of the same one.
  - YouTube's own ways of getting a stream, when YouTube blocks them (bot check, "PoToken"), are skipped for 20 minutes instead of costing about 10 seconds on every attempt.
  - Checking a stream address no longer downloads the whole file from servers that ignore partial requests.
- **Infinite play**: when the queue ends, similar songs (the radio of the last songs played) are added a few at a time, skipping songs already heard in this session. Starting from Recommendations or Recently played no longer goes round the same list. Repeat all / repeat one keep their meaning; Settings → Playback turns it off. No network is used until the queue is about to run out.
- **Smooth transitions** (Settings → Sound → Transitions, on by default): crossfade between songs (2 to 12 s, 6 s by default) and gentle fades on play, pause and skip (150 to 800 ms). Never between songs of the same album that follow each other (gapless albums). Unplugging headphones still pauses at once.
- **Themes** (Settings → General → Theme): classic dark; colors (18 accents, any other hue with a slider, 12 backgrounds, dark or light); follows the song (accent from the playing song's artwork); picture (six pictures drawn by Osound: cherry blossoms, starry night, northern lights, sunset, ocean, misty mountains, or your own photo, kept on the phone). Colors are taken from the picture and checked for contrast; the picture is veiled, blurred if you want, drawn once and kept on disk. The player keeps its dark look.
- **Media notification**: the Osound logo replaces the generic music note (status bar and notification), and songs without artwork show the Osound logo instead of an empty placeholder.
- **iOS**: no longer a pre-release. The SideStore install stays the way to go: no better free way exists. README, release notes and the SideStore source updated.
- Tests: servers that ignore partial requests, cut answers, web pages instead of audio, broken cache files, contrast checks, colors taken from a picture, theme and transition settings and screens.

## [1.2.2] - 2026-12-03

Like and repeat in the playback notification, add to playlist from the full player, and screenshots.

- **Playback notification** (Android): new **like** and **repeat** buttons next to previous, play/pause and next. The heart fills when the song is liked (from the notification or anywhere in the app); repeat cycles off → repeat all → repeat one, dimmed when off and with a "1" for repeat one. The like button sits between next and repeat, so repeat is not right next to next. On Android 13 and newer they show as the media controls' two extra buttons; the compact view keeps previous, play/pause and next.
- **Now Playing**: new **add to playlist** button next to the heart (same "save to which playlist?" sheet as the song menu).
- **Mini player**: like and repeat moved a little closer to play/pause.
- **README**: screenshots of the app.

## [1.2.1] - 2026-12-03

Mini player fixes, and the next steps on the roadmap.

- **Mini player** (the full-screen player is unchanged):
  - **Like button**: tap to like or unlike the song; **press and hold** to choose which playlist to save it to (or create a new one).
  - **Repeat button**: now in its own fixed-size slot, so it can no longer be squeezed out of the bar, and set apart from play/pause by a clear gap to avoid hitting the wrong one.
- Roadmap: new items, first in line: **infinite play** (playback keeps going with similar songs instead of looping over Recommendations or Recently played), **smooth transitions** (crossfade between songs and gentle fades on play, pause and skip; configurable, on by default) and **themes** (every color, background pictures with matching colors, built-in pictures like cherry blossoms and a starry sky).
- Tests: the mini player shows like, repeat and play/pause on small and regular phone widths.

## [1.2.0] - 2026-12-03

Playlists that travel: share yours, bring the ones you made elsewhere, and play your own music files. No account, no server, no new permission.

- **Share a playlist** (share button on a playlist):
  - **as text**: a readable list of the songs, to paste in any message app, followed by one line of code that Osound reads back;
  - **as a file** (`.osound.json`), or **saved** to a file. It's the backup file format with just that playlist, so even Osound 1.1 can open it through Restore.
  - Songs from your own files are shared by title and artist only (never the file name); the other phone finds them with the search.
- **Import a playlist** (Library → + → Import a playlist), from:
  - a **public link**: YouTube Music and YouTube, Deezer (whole playlist), Spotify (first 100 songs, a limit of Spotify's public page), Apple Music. Osound says which site it will contact and waits for your OK, then reads that one public page once, without any account;
  - an **export file**: CSV or JSON from export tools (Exportify, TuneMyMusic, Soundiiz…), Spotify's account data download, Apple Music's Export Playlist (text or XML), M3U playlists;
  - **pasted text**: a shared Osound playlist, or one song per line.
  - Each song is found with the search (one search per song, at most three at a time). Live versions, covers, karaoke, loops and songs of a very different length are not taken for the real one. You see the progress, can stop at any time and keep what was found, and get the list of songs that couldn't be found, with a button to copy it.
  - A file with several playlists (account data, a CSV with a playlist column) lets you pick which ones to import. A name already used gets " (2)".
- **Your own music files** (Library → On this phone): add songs from your phone with the system file picker (MP3, M4A/AAC, FLAC, WAV, and Ogg/Opus on Android). They play offline with everything else: favorites, playlists, queue, lock screen, Bluetooth. Titles, artists and albums are read from the files' tags (or their names).
  - No storage or media permission: Osound keeps its own copy of each file you pick, in its private storage. Removing a song from Osound deletes that copy, never your original.
  - Settings → Your data shows how much space they take and can delete them all.
- **Battery and network**: nothing new runs in the background. Imports only use the network while the import screen is open; songs from your phone never touch it (no search, no cache, no preloading).
- Roadmap: playlist sharing, imports from other services and the local player are done. Next: the desktop version.
- Tests: share text and file round trips, every import format and hostile files, the link page parsers, song matching, audio tag readers, the local songs library.

## [1.1.0] - 2026-12-03

Livelier controls, easier navigation, and a backup of your library. None of it uses the network, and nothing keeps running once the screen is still.

- **Repeat in the mini player**: a repeat button next to play/pause (off → repeat all → repeat one), so repeat no longer needs the full player.
- **Short animations that answer each tap**: play and pause morph into each other, the repeat arrows turn once around when repeat is turned on, the shuffle arrows cross over, the heart pops when you like a song, and menus and sheets (song options, queue, diagnostics) grow out of the button you tapped. Each one runs once for a few hundred milliseconds, then stops. They are drawn by Flutter's built-in animations (no image, no download) and are turned off by **Reduce animations** and by the system setting.
- **Settings in the bottom bar**: a tab of its own, after Library. The gear on the Home screen is gone.
- **Swipe between tabs**: swipe left or right to go to the next or previous tab (Home, Search, Library, Settings). Each tab keeps its scroll position and the screens opened in it. Inside a sub-screen (a playlist, the equalizer…) sideways gestures stay with that screen's sliders and lists.
- **Comfort touches**:
  - swipe the full player down to close it: it follows your finger and slides back up if you let go early;
  - swipe the mini player left or right to change song: it follows your finger too;
  - tap the current tab to go back to its first screen, and once there, back to the top of the list.
- **Battery**: only the tab on screen is built (plus its neighbor while you swipe). Tabs you left are kept as they were but not rebuilt, and their animations stop. Tapping a far tab jumps straight to it instead of sliding through the tabs in between. During a drag, only the moving card is redrawn.
- **Backup and transfer** (Settings → Library): save your favorites, playlists, listening history and settings to one file (`osound-backup-YYYY-MM-DD.json`) through the system's file picker, and restore it on this phone or a new one. Local only: no account, no server, no storage permission.
  - Before restoring, Osound shows what the file holds and its date.
  - Restoring adds to what's already there and deletes nothing: missing favorites are added, a playlist that exists on both phones gets the missing songs, history plays are merged. The settings from the file replace the current ones (language included) and apply right away.
  - Not in the file: things that belong to the phone, not to you (the list of public servers, the last server that worked, the version skipped in the updater).
  - The format (`osound-library`, version 1) is ready for the next roadmap items: sharing a playlist will use the same file with only that playlist, and imports from other apps will be turned into it.
  - Hardening: an opened file is size-limited (16 MB), every song and name is checked and cleaned, artwork addresses must be https, counts are capped, settings are only accepted from their allowed values, and a file with nothing valid is refused.
- Roadmap: the repeat button, navigation and backup items are done.
- Tests: backup round trip, restore merge on another phone, hostile files, and one-shot animations (run once, then idle; skipped with reduced motion).

## [1.0.1] - 2026-12-03

Fix: after a while, songs refused to start until the app was restarted.

- **Cause**: when a public Invidious/Piped server failed once, for any reason, Osound put it at the end of its list until the app was restarted. One HTTP 500 for a single song (often while quietly preparing the next song in the background) was enough to push away the only server that worked. Osound tries 3 servers per song, so that server was never tried again and every following song failed, then playback stopped after 3 failures in a row. Restarting the app cleared the list, which is why it "fixed itself".
- **Servers are now judged fairly**:
  - an error that only concerns one song (HTTP 500, song missing, stream refused) only moves the server back for that song; it stays first for all the others;
  - a server that is really down (unreachable, timeout, 502/503/504, rate limited) is set aside for 1 minute, then 2, 4… up to 15 minutes, and tried again after that; one success clears it;
  - when every server is set aside, the one coming back soonest is tried first.
- **Lighter next-song preparation**: preparing the next song in the background now asks only the first source (the servers), once. Before, it also ran every YouTube fallback (up to 20 s of requests for a song that might never play). If it finds nothing, the full search runs when the song actually starts, and a failed preparation never counts against a server for that song.
- **Fresh start after a failure**: picking a song, Next, Previous or Play after playback stopped on errors now starts counting failures from zero again, instead of giving up after the first new failure.
- **Clearer diagnostics log**: everything done in the background for the next song is prefixed with `[titre suivant]` (it used to look like the current song was searched again), the servers tried are listed, each failure says whether the server is set aside or stays first, and failures show the attempt number.
- Roadmap: two interface items added at the top of the list: a repeat button in the mini player with short animations on taps (repeat, shuffle, play, menus), and easier navigation (Settings in the bottom bar, swipe between tabs). Both without extra battery or network use.
- Tests: server health rules, including the exact sequence from the bug report.

## [1.0.0] - 2026-12-03

Osound 1.0: control over the sound and the battery. Everything below is in **Settings**, works on the phone only, and keeps Osound as light as before.

- **In the background** (Settings → Battery): by default, when Osound is in the background and nothing plays, it stops after 5 minutes (player released, and on Android the app closes, so nothing stays in memory). Other choices: stop completely when its window is closed (swiped away from recent apps, even if music plays), or as soon as it leaves the screen (home button, other app, screen off; music stops too). On iPhone, the app can't close itself: it is released and iOS suspends it.
- **Audio quality** (Settings → Sound): Automatic, Max, High, Medium, Low.
  - High is AAC 128 kbit/s, decoded by the phone's chip: the default, and what Osound always played before.
  - Max is the best stream available: Opus 160 kbit/s on Android, AAC 128 on iPhone (its player can't play Opus).
  - Medium is about 70 kbit/s, Low about 50 kbit/s (the smallest download).
  - Automatic picks Low, Medium or High from the download speed measured on the last songs (no speed test, no extra request); it doesn't go to Max, to stay light on the battery.
  - Songs already on the phone replay in the quality they were saved in.
- **Volume normalization** (Settings → Sound, on by default): every song plays at about the same loudness, no jump between a quiet and a loud one. Osound uses the loudness YouTube measures for each track; when the server doesn't give it (Invidious / Piped), a safe fixed gain close to the usual correction is used. Loud songs are lowered on every platform; quiet songs are raised (up to +6 dB) on Android only.
- **Equalizer** (Settings → Sound): bands and 9 presets (flat, bass, treble, vocals, rock, pop, electronic, classical, acoustic) plus your own curve, applied on the phone to Osound only. The bands are your phone's own. Android only for now: on iPhone, the player Osound uses doesn't accept audio effects (the screen says so).
- **Volume limiter** (Settings → Sound): a cap on Osound's output level, from −1 to −20 dBFS. It is the same on every phone, pair of headphones or speaker, and takes the equalizer's boosts into account. Honest limit, written on the screen: an app can't measure the real loudness in your ears (dB SPL), which depends on the headphones and needs calibrated hardware. The screen explains the system's own hearing protection (Android "sound dose" on supported phones, with a button to the sound settings; iPhone Headphone Safety), which counts Osound like any music app.
- **Settings presets** (Settings → General):
  - Ready-made: **Battery saver** (medium quality, no equalizer, fewer animations, bigger cache), **Performance** (max quality, biggest cache, kept ready in the background), **Compatibility** (AAC 128 kbit/s and no audio effects, for phones where playback has trouble).
  - **Three custom presets** (#1, #2, #3): save your current settings, name, apply, rename or delete them.
  - **Export and import** as a file (`osound-presets.json`), through the system's file picker, with no storage permission: nothing is stored on a server, so this is how to move presets to a new phone or share them. A preset never contains your language, audio source, history or privacy settings, and an imported file is checked value by value.
  - Ready-made presets never change the volume limiter.
- Settings → Reset settings also resets the new sound and battery settings; your custom presets are kept.
- Your data: the loudness of played songs (a few bytes each, for normalization) is listed with the audio cache and deleted by **Clear everything**.
- Roadmap: the six items above are done; a **desktop version (Windows, Linux, macOS)** is added after the local player.
- New dependency: `file_picker` (system file picker for the presets file).
- Tests: format choice per quality and platform, Automatic thresholds, normalization and limiter math, equalizer curves, presets (ready-made, custom, file round trip, hostile files), close behavior timing, new Settings screens.

## [0.10.0] - 2026-12-03

Osound now speaks English, French, Spanish and German.

- **Language screen on first launch**: before the app opens, Osound asks which language to use, with the phone's language already selected (English if the phone uses another language). The screen's own texts switch as soon as you tap a language, so you see the result before tapping **Continue**.
- **Settings → General → Language**: change the language at any time; the whole app switches right away, no restart.
- Every text of the app is translated: tabs, home, search, library, player, queue, menus, messages, the update popup, the iOS signature reminder, all Settings screens, "Your data" and "Security" notes, and error messages. The launch screen's error text follows the phone's language, and so does the Android notification channel name.
- Sizes and dates follow the language ("12.3 MB" in English, "12,3 Mo" in French; the SideStore signature date in the local format).
- Updater: the Android check of a downloaded update now returns a short code, turned into a message in your language.
- Unchanged: the 🐞 diagnostics log stays in French (it is meant for bug reports). On the Now Playing screen, other languages show "Loading…" or "Playback failed" instead of its last line.
- Light: the translations are compiled into the app (no download, no file read at startup); "Reset settings" keeps the language.
- Tests: language setting validation and reset, plural forms, sizes per language, first-launch language screen, language picker in Settings, Settings in English, update refusal codes.

## [0.9.0] - 2026-12-03

Simpler iOS install: no computer on iOS 27 or newer, and the 7-day signature renewed automatically. No change for Android users.

- iOS install guide (README) rewritten: a table tells which setup fits your iOS version. On iOS 27+, SideInstaller installs SideStore directly on the iPhone, with no computer; on iOS 17.4 to 26.x a computer is needed once (iloader).
- Automatic renewal: a one-minute Shortcuts automation (every night, SideStore "Refresh All Apps") keeps Osound signed, so the 7-day limit of a free Apple ID never shows up.
- iOS: Osound reads when its signature expires. **Réglages → Mises à jour** shows the date ("Signature valable jusqu'au…"), and at startup a message warns when it expires within 2 days, with a **Renouveler** button that opens SideStore.
- README: comparison of every way to install on iPhone (SideStore, TrollStore, AltStore, Sideloadly, AltStore PAL, paid signing services, web app), with why SideStore is the default.
- **Install page for iPhone** (`docs/`, GitHub Pages): open it in Safari and follow the buttons, one per step: LocalDevVPN, SideStore (SideInstaller on iOS 27+), **Installer Osound** in one tap (SideStore opens and installs the latest version), the SideStore source, and the Shortcuts automation. Also links to the APK for Android.
- Releases: the iOS file is also published as `osound-ios.ipa` (fixed name), so `releases/latest/download/osound-ios.ipa` always gives the latest version.
- README: the iOS comparison now also covers the paid options (TestFlight, Ad Hoc), with their cost and limits.
- Tests: renewal reminder and its delay text.

## [0.8.0] - 2026-12-03

A smoother, calmer interface and a real launch screen, with the same lightness as before: every animation is short and runs once, nothing loops, so battery and network use don't change.

- New Osound logo (green ring around three equalizer bars), used for the app icon on Android and iOS (adaptive and themed icon on Android 8+ / 13+) and the launch screen.
- Launch screen: the logo appears instantly on the app's dark background (native screen on Android and iOS, no more white flash), then "By On55db" and the app version show under it. The app setup runs while it is on screen and the app fades in as soon as it is ready: the splash adds little or nothing to the startup time.
- If the app can't start (storage error…), the launch screen says so instead of closing.
- Smoother: switching tabs fades the new tab in; loading, results and errors cross-fade instead of jumping; the mini-player slides in with the first track and its title cross-fades on each track change.
- Less intrusive: a new version found at startup is offered in a small message with a **Voir** button instead of a popup over the app; messages float above the mini-player instead of pushing it; menus and sheets have a drag handle and rounded corners.
- Lighter touch feedback: plain ripple instead of the shader-based sparkle effect (less GPU work on every tap).
- Settings → Général → **Réduire les animations**: screens change instantly, with no animation. The phone's own "remove animations" setting does the same.
- Build: GitHub Actions moved to their Node.js 24 versions (`actions/upload-artifact@v7`, `actions/download-artifact@v8`, `softprops/action-gh-release@v3`), which removes the Node.js 20 deprecation warning.
- Tests: launch screen (text, hand-over to the app, startup error) and the new setting.

## [0.7.0] - 2026-12-03

First iOS version, as a pre-release for testing: same features as Android, built and released at the same time. No change for Android users.

- iOS: every release now also contains `osound-vX.Y.Z-ios.ipa`, for iPhone and iPad on iOS 15 or newer. It is built by GitHub Actions from the same code as the APKs and published in the same release (a release is only published when both builds succeed), so both platforms always have the same version.
- iOS: installed for free with **SideStore** (no paid Apple account, a computer only once to install SideStore; steps in the README). Each release also publishes the Osound source for SideStore (`osound-sidestore.json`, always at the same address): SideStore lists Osound, renews it every 7 days in the background and shows its updates.
- iOS: background playback with lock screen, Control Center and headphone (Bluetooth) controls; search, library, history, audio cache and offline replay, Invidious/Piped sources and Settings work as on Android.
- iOS updates: Osound checks the official releases at startup with the same channels (Toutes, Mineures, Majeures, Manuel) and shows the popup with the patch notes. **Mettre à jour** hands the new version to SideStore, which installs it over the current app and keeps your data (the release page opens if SideStore isn't installed). Settings → Mises à jour → **Ajouter la source Osound à SideStore**.
- iOS security: **Écran privé** hides the app's content in the app switcher (iOS doesn't let apps block screenshots). Osound's data is excluded from iCloud and computer backups.
- Settings and "Vos données": texts adapted to each platform.
- Release notes now end with a short "iOS (pre-release)" note.
- Build: the iOS job runs on a pinned `macos-15-intel` runner and stops after 45 minutes if stuck.
- Tests: choice of the iOS file in a release.

## [0.6.0] - 2026-12-03

A real Settings screen: simple by default, complete in advanced mode, with clear notes about your data and a security layer. No change to audio quality, playback, battery savings or compatibility (Android 7.0+).

- Settings: new layout in sections (Lecture, Bibliothèque, Stockage, Mises à jour, Confidentialité et sécurité, Général). The essentials are shown by default; turn on **Mode avancé** at the bottom to see every setting.
- Settings: **Historique d'écoute** can be turned off (nothing is recorded any more) and cleared in one tap.
- Settings: **Cache audio** shows the space used, with a **Vider** button (the track being played is kept).
- Advanced mode: cache size limit (128 MB to 2 GB, 512 MB by default), history length (25 to 200 tracks), preload of the next track on or off, "ignored" update shown again, and **Réinitialiser les réglages**.
- Settings: the audio source and the updates now have their own pages; current choice shown on the main screen.
- **Vos données**: a new page that explains what Osound stores on your phone (library, history, caches, stream addresses, YouTube session, diagnostics log, settings), where, how big it is, and what goes out to which server (and what never does). Each item can be deleted, or everything at once.
- **Sécurité**: new **Écran privé** option (hides Osound in recent apps and blocks screenshots, off by default) and **Mémoriser la session YouTube** option, plus the list of protections that are always on.
- Security: Osound's data is no longer copied to a new phone by Android's device-to-device transfer (Android 12+), on top of the existing "no cloud backup".
- Security: a server address must use HTTPS (plain HTTP only for a server on your local network) and can't contain a password; an unknown or damaged setting value falls back to its default.
- At the bottom of Settings: the app version and "By On55db".
- Tests: settings validation and reset, cache clearing, Settings screens in basic and advanced mode.

## [0.5.0] - 2026-12-03

Built-in updater: Osound updates itself from the official releases, keeping all your data.

- Updates: when the app starts (once, not continuously), Osound checks the official releases of On55db-F/Osound and shows a popup with the new version and its patch notes: **Installer**, **Plus tard** or **Ignorer cette version**.
- Updates: the APK matching the phone's processor is picked automatically (ARM 64-bit, ARM 32-bit or x86_64, universal APK as a fallback), downloaded with a progress bar, then installed over the current app through Android's normal update flow. Favorites, playlists, history, settings and cache are kept.
- Updates: before installing, the file is checked: SHA-256 published by GitHub, package name, version, and same signing key as the installed app. Only files from the official repository are accepted.
- Updates: cleanup: the downloaded APK is deleted as soon as Android has copied it; leftovers (download folder, unfinished installs) are removed at the next launch. A message confirms the new version after an update.
- Settings: new "Mises à jour" section: **Toutes** (default), **Mineures** (no small fixes), **Majeures** (only 1.0.0, 2.0.0…) or **Manuel** (no automatic check, the button opens the GitHub releases page), plus a "Rechercher une mise à jour" button and the installed version.
- Releases: each release now has one APK per processor type (`-arm64-v8a`, `-armeabi-v7a`, `-x86_64`) plus the universal APK, all signed with a single official key (GitHub secrets). Releases are no longer published without that key.
- **One-time step**: versions 0.4.0 and older were each signed with a different temporary key, so Android can't update them in place. Uninstall the old version once and install 0.5.0; later updates happen inside the app.
- Tests: version channels, release parsing and APK choice.

## [0.4.0] - 2026-12-02

Second (and last) basic optimization pass. No change to audio quality, features or compatibility (Android 7.0+).

- Playback: the whole track is downloaded to disk in one burst as soon as it starts, instead of following the player's buffer. The radio works a few seconds per track then sleeps. The player reads from disk; a far seek still goes straight to the network.
- Playback: after the first 512 KB chunk (quick start), chunks are 1 MB: half as many requests per track.
- Playback: resolved stream addresses are kept on the device until they expire, so a recent track starts with no lookup even after the app was closed.
- Interface: animations of hidden tabs are paused (they kept running behind the visible tab).
- Artwork: own disk cache of 2000 images kept 60 days (the default kept 200, so big libraries downloaded thumbnails again). Thumbnails are downloaded once more after this update.
- History: playing the same track again (loop) no longer rewrites the history or rebuilds the home screen.
- Startup: storage, audio session and audio cache open in parallel; the screen orientation and the last-exit report no longer block startup.
- Diagnostics: the log file stays open for the whole run and lines are no longer forced to disk one by one (they still survive a crash); the file is capped at 1000 lines per run. `debugPrint` does nothing in release builds (no logcat output).
- Tests: whole-track download (one download, rest read from disk).

## [0.3.0] - 2026-12-02

First optimization pass (battery and time to first sound). No feature or audio quality change.

- Disk cache is back, built into the chunked download: while a track plays, the bytes downloaded from its start are written to disk. A track played to the end is replayed (loop, repeat, seeking back, later plays) from the phone, with no network. Limit unchanged (512 MB, least recently played removed first).
- Next track: once the current track is fully downloaded, the first ~30 s (512 KB) of the next track are downloaded in the same network burst, so it starts from disk without waiting.
- One shared HTTP connection pool for search, the Invidious/Piped API, URL checks and the audio download: the connection opened to check a stream is reused for the first chunk (no second TLS handshake). URL checks read their 2 bytes instead of cancelling, so the connection stays reusable.
- When the stream size is known, the start and the end of the file are checked in parallel (one round trip less).
- The public instance list, when older than 24 h, is used right away and refreshed in the background, instead of making playback wait.
- Tests: disk cache (replay without network, prefetched head, part from another size discarded).

## [0.2.0] - 2026-12-02

- Playback: audio can now come from an Invidious or Piped server, open-source YouTube front-ends that handle YouTube's protections on their side. Search, radios, artwork and metadata still come from InnerTube. These servers are tried first, then the direct YouTube strategies.
- New Settings screen (gear icon on the home screen), "Source audio":
  - **Automatique** (default): public instances from the official lists (api.invidious.io for Invidious, the TeamPiped documentation for Piped), fetched dynamically, kept for 24 h, never hardcoded. Up to 3 instances are tried per track; the last one that worked goes first, the ones that failed go last.
  - **Mon serveur**: an Invidious address or a Piped API address typed by the user (for example a self-hosted one), with a test button that detects the server type.
  - **Désactivé**: YouTube directly only, as before.
- Stream resolution timeout raised to 50 s (55 s in the player) to leave time for the servers.
- Tests: parsers for both instance lists and both stream APIs, server address normalization.

## [0.1.6] - 2026-12-02

- Playback: removed the youtube_explode TV and ANDROID_MUSIC strategies added in 0.1.5. With youtube_explode 3.1.0 the TV client returns URLs with no host and ANDROID_MUSIC is refused, so they only added 3 to 4 s per track. Direct IOS now runs before the slower explode IOS.
- Playback: no more session reset after a "not a bot" answer. The device log showed a fresh visitorData gets the same answer, so the reset only added a request per track. The visitor session is kept for 7 days.
- Playback: when every strategy is blocked by YouTube's anti-bot protections, the on-screen message now says so first.

## [0.1.5] - 2026-12-02

- Playback: InnerTube requests now carry a proper visitor session. On the first request the app asks YouTube for a `visitorData` (`visitor_id` endpoint), stores it on the device for up to 7 days and sends it back in `context.client.visitorData` and `X-Goog-Visitor-Id`, like the official apps. YouTube's visitor cookies are kept in memory and sent back too.
- Playback: after a "Sign in to confirm you're not a bot" answer, the session is reset so the next attempt starts with a new one.
- Playback: two more strategies through youtube_explode, with its TV and ANDROID_MUSIC clients (7 in total). Stream resolution timeout raised to 35 s to leave them time.
- Tests: parser test for `visitorData`.

## [0.1.4] - 2026-12-02

- Playback: streams that YouTube cuts after the first megabyte (it now asks for a "PoToken" from these clients) are detected before playback, by also checking the end of the file. That strategy is skipped and the next one is tried, instead of playing 30 seconds and then failing with HTTP 403.
- Diagnostics: the "Content size below specified contentLength" error from just_audio's local proxy, raised when a download stops early, is no longer logged as an unhandled error (the real cause is already in the log).

## [0.1.3] - 2026-12-02

- Playback: fixed the app closing (or "app not responding") as soon as playback started. The release build stripped the notification icon, which is only referenced by name from Dart, so Android rejected the playback notification and killed the app. `res/raw/keep.xml` now keeps it.
- Diagnostics: the 🐞 log is also written to a small file in the app's private storage, so it survives a crash and is shown again on the next launch.
- Diagnostics: on the next launch, the log shows why Android stopped the app last time (crash with its stack trace, and on Android 11+ the system's reason, with the thread dump for an "app not responding").
- Diagnostics: uncaught Dart errors are recorded in the log.

## [0.1.2] - 2026-12-02

- Playback: fixed the hang right after "stream found". The request shared between the player and the prefetch waited on itself and never completed, so the player never received the stream. This bug was there since the first version and likely caused the endless loading from the start.
- Playback: safety timeout of 40 s around stream resolution, so loading can no longer wait forever whatever happens inside the source.
- Diagnostics: new log lines after the stream is found (stream handed to the player, data requested by the player, every player state change, playback requested), so a log shows exactly where playback stops.
- Tests: regression test for the shared request.

## [0.1.1] - 2026-12-02

- Playback: Osound now downloads the audio itself, in 512 KB chunks, instead of letting the native player open a single long request that YouTube throttles or cuts (likely cause of the endless loading).
- Playback: if a track stays stuck for 15 s without receiving data, Osound switches to another method (up to 3 attempts per track, the last one with direct playback), then shows an error instead of loading forever.
- Diagnostics: the "Now Playing" screen shows the current step while loading; the 🐞 button and the "Details" button on errors open the full log, which can be copied. It stays in memory on the phone, nothing is sent.
- Android: audio decoding on the DSP ("audio offload") disabled to rule out another possible cause of blocking.
- Repository: code comments, README, changelog and tooling switched to English. The app's user-facing text stays in French.

## [0.1.0] - 2026-12-02

- First version: home, search, library, playlists, full-screen player, mini-player, background playback.
- InnerTube audio source with 5 stream resolution strategies and a check of each URL before playback (endless-loading fix, still to be validated on a device).
