# Roadmap

What's planned for Osound, in order of priority. Details of each release are in [CHANGELOG.md](CHANGELOG.md).

## Done

- ✅ **Playback through Invidious / Piped** (0.2.0): sound from public servers or your own, YouTube directly as a fallback.
- ✅ **Optimization passes** (0.3.0, 0.4.0): whole song downloaded in one burst, offline replay from the disk cache, next song preloaded, shared connections, lighter startup. Battery and time to first sound, with no change to audio quality.
- ✅ **Built-in updater** (0.5.0): new versions offered in the app, verified and installed over the current one, keeping your data. One fixed signing key for all releases.
- ✅ **Right file picked automatically** (0.5.0, 0.7.0): the updater detects the phone's system and processor (Android arm64 / armv7 / x86_64, iOS) and downloads the matching release file.
- ✅ **Update channels** (0.5.0): in Settings, all updates (default), minor, major, or manual (opens the GitHub releases page).
- ✅ **A real Settings screen** (0.6.0): basic settings, advanced mode, "Your data" notes, security layer, app version and "By On55db" at the bottom.
- ✅ **iOS version** (0.7.0, released in 1.9.0): an unsigned `.ipa` with the same features as Android, built and published in the same release as the APKs on every version, installed with SideStore. Pre-release label dropped in 1.9.0: no better free way exists.
- ✅ **Smoother, more intuitive interface** (0.8.0): short one-shot animations (tabs, loading, mini-player), less intrusive update offer and messages, a "reduce animations" setting, a new logo and a fast launch screen with "By On55db" and the version under the logo. Same battery and network use as before.
- ✅ **Simpler iOS install** (0.9.0): no computer on iOS 27+ (SideInstaller), automatic nightly renewal with a Shortcuts automation, expiry date and reminder in the app.
- ✅ **Languages** (0.10.0): Osound in English, French, Spanish and German. On first launch a language screen (the phone's language preselected) asks which one to use; it can be changed any time in Settings → General → Language.
- ✅ **App close behavior** (1.0.0): by default Osound stops after 5 minutes in the background with nothing playing; it can instead stop when its window is closed, or as soon as it leaves the screen.
- ✅ **Audio quality** (1.0.0): Automatic (follows the measured connection speed), Max, High, Medium, Low.
- ✅ **Volume normalization** (1.0.0): every track at the same loudness, using the loudness YouTube measures (a safe fixed gain when the server doesn't give it).
- ✅ **Equalizer** (1.0.0): bands and presets, applied on the device (Android; not possible yet with the iOS player).
- ✅ **Volume limiter** (1.0.0): a cap on Osound's own digital output (dBFS), with an honest note on what an app can't measure (dB SPL) and a shortcut to the system's hearing protection.
- ✅ **Settings presets** (1.0.0): battery saver, performance, compatibility, three custom presets, export and import as a file.

- ✅ **Repeat button and livelier controls** (1.1.0): repeat in the mini player (off → all → one); one-shot animations on taps (play/pause morph, repeat turn, shuffle cross-over, heart pop, menus opening from the tapped button), turned off by "reduce animations" and the system setting.
- ✅ **More intuitive navigation** (1.1.0): Settings as a tab of its own, swipe between tabs keeping their scroll position, swipe down to close the full player, swipe the mini player to change song, tap the current tab to go back to the top. Hidden tabs are not rebuilt.
- ✅ **Backup and local transfer** (1.1.0): favorites, playlists, history and settings saved to a file and restored on any phone, added to what's already there. Local only, no account, no server.
- ✅ **Playlist sharing and export** (1.2.0): share a playlist as text (readable list + a code Osound reads back) or as a file in the backup format, through the phone's share menu; open one shared by someone else. No link, no server.
- ✅ **Import playlists from other services** (1.2.0): public links (YouTube Music, YouTube, Deezer, Spotify up to 100 songs, Apple Music), export files (CSV/JSON from export tools, Spotify account data, Apple Music text/XML, M3U) and plain lists; songs found with the search, the ones not found listed.
- ✅ **Local player** (1.2.0): music files from the phone in the same library (favorites, playlists, queue), picked with the system file picker, no storage permission.
- ✅ **Infinite play** (1.9.0): when the queue ends, similar songs not heard yet in the session are added a few at a time (radio of the last songs played), from anywhere; repeat modes unchanged; can be turned off.
- ✅ **Smooth transitions** (1.9.0): crossfade between songs and gentle fades on play, pause and skip, adjustable, on by default, never inside gapless albums.
- ✅ **Themes** (1.9.0): classic, any colors (dark or light), follows the artwork, and pictures (six built-in ones drawn by Osound, or your own photo) with colors taken from them and checked for contrast; drawn once, no extra battery.
- ✅ **Osound logo in the media notification** and **iOS out of pre-release** (1.9.0).

## Next

Ordered by priority. Version 1.9.0 closes the 1.x series; the desktop version comes next, as 2.0.0. Among the rest, items that others depend on come first: the desktop version reuses the local player and the backup file. Anything that sends data outside Osound is off by default and explained before it is turned on.

### 1. Desktop version (Windows, Linux, macOS), for 2.0.0

- Osound on computers, with the same features, settings and presets as on phones; the backup file moves a library between phone and computer.
- Media keys and the system's media controls (Windows media overlay, MPRIS on Linux, Now Playing on macOS), and the close behavior settings applied to the window.
- Built and published in the same release as Android and iOS: installer and portable version for Windows, AppImage for Linux, `.dmg` for macOS (not signed by Apple at first, with honest install steps).

### 2. Podcasts

- Search, subscribe and listen to podcasts (public RSS feeds), with resume where you stopped.

### 3. Privacy proxy

- Hide the user's real IP address from YouTube Music and the Invidious/Piped servers, without slowing loading or costing battery.
- Automatic: a community proxy (Piped/Invidious proxies or volunteer-run servers), chosen by availability, speed and latency.
- Personal: the user's own proxy server.
- Direct connection: no extra protection (today's behavior).
- The "Your data" page will say who sees what in each mode.

### 4. YouTube account sync

- Optional sign-in with a YouTube account to sync playlists, recent plays and more, both ways.
- Off by default, with a clear notice before sign-in: more data (account, listening activity) goes to YouTube.

### 5. Discord Rich Presence

- Show what you're listening to on Discord.
- Off by default; turning it on shows a notice and asks for confirmation, because the track and artist then leave Osound and are sent to Discord.

### 6. Jam

- Listen together: several people share one queue in real time.

### 7. MCP

- An MCP server so an AI assistant can control Osound (search, play, queue, playlists) on the user's request.

## Later

More items will be added later.
