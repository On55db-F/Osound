# Roadmap

What's planned for Osound, in order of priority. Details of each release are in [CHANGELOG.md](CHANGELOG.md).

## Done

- ✅ **Playback through Invidious / Piped** (0.2.0): sound from public servers or your own, YouTube directly as a fallback.
- ✅ **Optimization passes** (0.3.0, 0.4.0): whole song downloaded in one burst, offline replay from the disk cache, next song preloaded, shared connections, lighter startup. Battery and time to first sound, with no change to audio quality.
- ✅ **Built-in updater** (0.5.0): new versions offered in the app, verified and installed over the current one, keeping your data. One fixed signing key for all releases.
- ✅ **Right file picked automatically** (0.5.0, 0.7.0): the updater detects the phone's system and processor (Android arm64 / armv7 / x86_64, iOS) and downloads the matching release file.
- ✅ **Update channels** (0.5.0): in Settings, all updates (default), minor, major, or manual (opens the GitHub releases page).
- ✅ **A real Settings screen** (0.6.0): basic settings, advanced mode, "Your data" notes, security layer, app version and "By On55db" at the bottom.
- ✅ **iOS pre-release** (0.7.0): an unsigned `.ipa` with the same features as Android, built and published in the same release as the APKs on every version. Still to do: testing on real iPhones, then dropping the "pre-release" label.
- ✅ **Smoother, more intuitive interface** (0.8.0): short one-shot animations (tabs, loading, mini-player), less intrusive update offer and messages, a "reduce animations" setting, a new logo and a fast launch screen with "By On55db" and the version under the logo. Same battery and network use as before.
- ✅ **Simpler iOS install** (0.9.0): no computer on iOS 27+ (SideInstaller), automatic nightly renewal with a Shortcuts automation, expiry date and reminder in the app.
- ✅ **Languages** (0.10.0): Osound in English, French, Spanish and German. On first launch a language screen (the phone's language preselected) asks which one to use; it can be changed any time in Settings → General → Language.
- ✅ **App close behavior** (1.0.0): by default Osound stops after 5 minutes in the background with nothing playing; it can instead stop when its window is closed, or as soon as it leaves the screen.
- ✅ **Audio quality** (1.0.0): Automatic (follows the measured connection speed), Max, High, Medium, Low.
- ✅ **Volume normalization** (1.0.0): every track at the same loudness, using the loudness YouTube measures (a safe fixed gain when the server doesn't give it).
- ✅ **Equalizer** (1.0.0): bands and presets, applied on the device (Android; not possible yet with the iOS player).
- ✅ **Volume limiter** (1.0.0): a cap on Osound's own digital output (dBFS), with an honest note on what an app can't measure (dB SPL) and a shortcut to the system's hearing protection.
- ✅ **Settings presets** (1.0.0): battery saver, performance, compatibility, three custom presets, export and import as a file.

## Next

Ordered by priority. Items that others depend on come first: the backup file format before sharing and importing, the local player before the desktop version that reuses it. Anything that sends data outside Osound is off by default and explained before it is turned on.

The two interface items come first: they only touch the app's screens, build on the 0.8.0 animation work and the "reduce animations" setting, and don't depend on anything else. Like everything in the interface, they must not cost battery or network: no request, no looping animation, nothing running while nothing moves.

### 1. Repeat button and livelier controls

- A repeat button in the mini player (off → repeat all → repeat one), next to play/pause, so repeat no longer needs the full player.
- Short micro-animations that answer each tap: the repeat arrows turn once around when repeat is turned on, the shuffle arrows cross over, play/pause morphs, the like heart pops, menus and sheets open from the button that was tapped.
- One-shot only (a few hundred milliseconds, then nothing runs), drawn by Flutter's built-in animations with no extra asset or download; turned off by "reduce animations" and the system setting.

### 2. More intuitive navigation

- Settings reachable straight from the bottom bar, as a tab of its own.
- Swipe left or right to move to the next or previous tab (Home, Search, Library, Settings), in addition to tapping the bar; tabs keep their scroll position.
- Other comfort touches in the same spirit: swipe down on the full player to close it, swipe the mini player sideways to change track, a tap on the current tab scrolls back to the top.
- Pages that are not on screen are not rebuilt, so swiping costs no extra battery; nothing here uses the network.

### 3. Backup and local transfer

- Save the library (favorites, playlists, history, settings) to a file and restore it on another phone. Local only, no account, no server.

### 4. Playlist sharing and export

- Share an Osound playlist (file or link-free text) and open one shared by someone else; built on the backup file format.

### 5. Import playlists from other services

- Bring playlists from other music apps (from their export files or public playlist links).

### 6. Local player

- Play music files stored on the phone, in the same library.

### 7. Desktop version (Windows, Linux, macOS)

- Osound on computers, with the same features, settings and presets as on phones; the backup file moves a library between phone and computer.
- Media keys and the system's media controls (Windows media overlay, MPRIS on Linux, Now Playing on macOS), and the close behavior settings applied to the window.
- Built and published in the same release as Android and iOS: installer and portable version for Windows, AppImage for Linux, `.dmg` for macOS (not signed by Apple at first, with honest install steps).

### 8. Podcasts

- Search, subscribe and listen to podcasts (public RSS feeds), with resume where you stopped.

### 9. Privacy proxy

- Hide the user's real IP address from YouTube Music and the Invidious/Piped servers, without slowing loading or costing battery.
- Automatic: a community proxy (Piped/Invidious proxies or volunteer-run servers), chosen by availability, speed and latency.
- Personal: the user's own proxy server.
- Direct connection: no extra protection (today's behavior).
- The "Your data" page will say who sees what in each mode.

### 10. YouTube account sync

- Optional sign-in with a YouTube account to sync playlists, recent plays and more, both ways.
- Off by default, with a clear notice before sign-in: more data (account, listening activity) goes to YouTube.

### 11. Discord Rich Presence

- Show what you're listening to on Discord.
- Off by default; turning it on shows a notice and asks for confirmation, because the track and artist then leave Osound and are sent to Discord.

### 12. Jam

- Listen together: several people share one queue in real time.

### 13. MCP

- An MCP server so an AI assistant can control Osound (search, play, queue, playlists) on the user's request.

## Later

More items will be added later.
