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

## Next

Ordered by priority. Fixes to how playback behaves come first (infinite play, then crossfade), then the look of the app (themes). Among the rest, items that others depend on come first: the desktop version reuses the local player and the backup file. Anything that sends data outside Osound is off by default and explained before it is turned on.

### 1. Infinite play

- Playback never stops and never goes round in circles: when the queue ends, Osound keeps going with similar songs (same genre, mood and artists), fetched from the radio of the last tracks played.
- Fixes today's behavior: starting from Recommendations or Recently played loops back over that same list instead of moving on to new songs.
- Works from anywhere: a single searched song, an album, a playlist, Recommendations, Recently played. Songs already heard in the session are skipped, and the queue is topped up a few songs at a time (no network use until it is needed).
- "Repeat all" and "Repeat one" keep their meaning; a setting can turn infinite play off.

### 2. Smooth transitions (crossfade)

- Fade between songs: the end of one track blends into the next, with an adjustable length.
- Gentle fade in and out on play, pause and skip, instead of an abrupt cut.
- Configurable in Settings → Audio (on by default, can be turned off, durations adjustable). Turned off automatically for gapless albums where a fade would break the music.

### 3. Themes

- Color themes: a choice of accent and background colors covering the whole palette, plus the current dark theme and one that follows the playing song's artwork.
- Image themes: a background picture with the app's colors taken from the picture itself, so text, buttons and the player always match it.
- Built-in pictures (cherry blossoms / sakura, a starry night sky, and more), and your own photo from the phone (kept on the device only).
- Readable in every case: the colors are checked for contrast, and the picture is dimmed or blurred behind lists. Images are drawn once and cached, so themes cost no extra battery.

### 4. Desktop version (Windows, Linux, macOS)

- Osound on computers, with the same features, settings and presets as on phones; the backup file moves a library between phone and computer.
- Media keys and the system's media controls (Windows media overlay, MPRIS on Linux, Now Playing on macOS), and the close behavior settings applied to the window.
- Built and published in the same release as Android and iOS: installer and portable version for Windows, AppImage for Linux, `.dmg` for macOS (not signed by Apple at first, with honest install steps).

### 5. Podcasts

- Search, subscribe and listen to podcasts (public RSS feeds), with resume where you stopped.

### 6. Privacy proxy

- Hide the user's real IP address from YouTube Music and the Invidious/Piped servers, without slowing loading or costing battery.
- Automatic: a community proxy (Piped/Invidious proxies or volunteer-run servers), chosen by availability, speed and latency.
- Personal: the user's own proxy server.
- Direct connection: no extra protection (today's behavior).
- The "Your data" page will say who sees what in each mode.

### 7. YouTube account sync

- Optional sign-in with a YouTube account to sync playlists, recent plays and more, both ways.
- Off by default, with a clear notice before sign-in: more data (account, listening activity) goes to YouTube.

### 8. Discord Rich Presence

- Show what you're listening to on Discord.
- Off by default; turning it on shows a notice and asks for confirmation, because the track and artist then leave Osound and are sent to Discord.

### 9. Jam

- Listen together: several people share one queue in real time.

### 10. MCP

- An MCP server so an AI assistant can control Osound (search, play, queue, playlists) on the user's request.

## Later

More items will be added later.
