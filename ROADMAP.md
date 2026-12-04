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
- ✅ **Desktop version** (2.0.0): Windows, Linux and macOS with the same features, settings and presets as on phones (except the equalizer, Android only for now); the backup file moves a library between phone and computer. Media keys and system media controls (Windows media overlay, Linux MPRIS, macOS Now Playing), close behavior applied to the window. Built and published in the same release as Android and iOS: Windows installer and portable version, Linux AppImage, macOS `.dmg` (not signed by Apple, with honest install steps).
- ✅ **Fast-skip guard** and **themes in presets and backups** (1.9.1): public servers rechecked; when fewer than two servers work, three quick skips in a row ask to let the song play 10 s, so the servers don't reject the app; themes that come with Osound go into presets and backup files (never your own photo).
- ✅ **PipePipe** (2.1.0, contributed by an external contributor): on Android the sound is found by the PipePipe extractors first, the public Invidious instances only take over after 2 failed attempts for a song. Search, artwork and song details still come from YouTube Music. Piped removed (no public instance worked any more). Computers and iOS now look like the Android version.

## Osound Provider (looking for funding)

**Funding needed: €30 or $30 per month.** Donation link coming soon.
<!-- TODO: add the donation link (GitHub Sponsors, Ko-fi or Liberapay) -->

- **What**: a private Invidious server dedicated to Osound, so the app no longer depends only on public servers, which YouTube increasingly blocks or which close their API to apps.
- **Where**: a VPS at [Infomaniak](https://www.infomaniak.com/), hosted in Switzerland: privacy-focused, GDPR and Swiss FADP compliant, ISO-certified data centers.
- **Why**: reliable playback (the goal is as close to 100 % uptime as possible; no host can guarantee it, so public servers stay as an automatic backup) and maximum privacy (no account, no ads, no listening history or logs kept on the server).
- **In the app**: Osound Provider tried first, then the public servers, with no setting to change. Like everything in Osound, the "Your data" page will say exactly what the server sees.
- **When**: as soon as the monthly funding is reached.

## Next

Ordered by priority, items that others depend on first. Everything after 2.0.0 follows the Osound policy: privacy first (anything that sends data outside Osound is off by default and explained before it is turned on), security, and no cost in performance or battery; computed on the device whenever possible.

### 1. Podcasts

- Search, subscribe and listen to podcasts (public RSS feeds), with resume where you stopped.
- Playback speed (1.2x, 1.5x, …), **skip silence** and **voice boost**, all computed on the device.

### 2. Privacy proxy

- Hide the user's real IP address from YouTube Music and the Invidious/Piped servers, without slowing loading or costing battery.
- Automatic: a community proxy (Piped/Invidious proxies or volunteer-run servers), chosen by availability, speed and latency.
- Personal: the user's own proxy server.
- Direct connection: no extra protection (today's behavior).
- The "Your data" page will say who sees what in each mode.

### 3. YouTube account sync

- Optional sign-in with a YouTube account to sync playlists, recent plays and more, both ways.
- Off by default, with a clear notice before sign-in: more data (account, listening activity) goes to YouTube.

### 4. Discord Rich Presence

- Show what you're listening to on Discord.
- Off by default; turning it on shows a notice and asks for confirmation, because the track and artist then leave Osound and are sent to Discord.

### 5. Jam

- Listen together: several people share one queue in real time.
- No Osound server: peer-to-peer (WebRTC) or the local network (mDNS on a shared Wi-Fi), so the queue goes straight from phone to phone.

### 6. MCP

- An MCP server so an AI assistant can control Osound (search, play, queue, playlists) on the user's request.

### 7. Lyrics

- Lyrics of the playing song, synced line by line when available (a free public lyrics database such as LRCLIB), fetched only when the lyrics view is opened and kept on the phone afterwards.

### 8. Sleep timer

- Stop after a chosen time, with a progressive fade-out over the last 30 seconds, or "stop at the end of the current song".

### 9. Explicit downloads (dedicated offline mode)

- Pin a playlist or an album to keep it offline, with a configurable storage limit; pinned songs are never removed by the cache cleaning.

### 10. Smart cache on Wi-Fi only

- Preload favorites or the most played songs only when the phone is on Wi-Fi and charging, so it costs neither mobile data nor battery.

### 11. Listening statistics, 100 % local (your private "Wrapped")

- Top artists, listening time per month, most replayed songs, computed from the history on the phone. Nothing is sent anywhere.

### 12. Smart playlists (dynamic auto-playlists)

- "Added this month", "Top 50 most played", "Never played", "Songs under 3 minutes"…, computed on the phone from the library, zero network.

### 13. Artist merge and name cleanup

- "Daft Punk", "Daft Punk - Topic" and "DaftPunkVEVO" shown as one artist in the library and the statistics.

### 14. Duplicates and dead links

- Find duplicate songs in the library, and songs that can no longer be played; offer an alternative version of the same title automatically.

### 15. Metadata editor (tags)

- Edit titles, artists and albums in the local player, and clean long YouTube titles (remove "(Official Music Video)", "[4K Remaster]"…).

### 16. SponsorBlock

- Automatically skip the non-music parts of music videos (intros, outros, talking) using the public SponsorBlock data. Off by default, adjustable per category; only the song's id is sent.

### 17. Pitch and speed control

- Change the playback speed and the pitch, separately, on the device.

### 18. Shuffle based on your listening

- A shuffle that leans towards what you usually listen to and like, computed on the phone from the local history and favorites. Only if it stays unobtrusive and if users ask for it.

### 19. Direct link opening (deep links)

- Open youtube.com, youtu.be, music.youtube.com and spotify.com links straight in Osound. Only if it stays unobtrusive and only music and podcasts are picked up, not ordinary videos.

### 20. Built-in music recognition

- An "Identify this sound" button using the open AcoustID / MusicBrainz databases: the audio fingerprint is computed on the phone and only that fingerprint is sent, never the recording. Only if it stays unobtrusive and private: the microphone is used only while the button is held, and no voice ever leaves the phone.

### 21. App lock and guest profile

- Biometric lock for the history, the settings and the backups; a temporary "incognito mode" that records nothing.

### 22. Optional backup encryption

- Protect a backup file with a password (AES encryption); without the password the file can't be read.

### 23. Phone as a remote on the local network

- Control Osound playing on a computer from the phone (or the other way round) over a local WebSocket, with pairing; no outside server.

### 24. Car mode (Android Auto and CarPlay)

- Large controls for driving, and Osound in Android Auto and CarPlay.

## OnoOS

[OnoOS](https://github.com/On55db-F/OnoOS) is an open-source operating system, also made by On55db, that aims to run Windows applications and drivers natively (NT-compatible, written from scratch), with no telemetry and light on modest hardware. It shares Osound's goals: privacy first, performance, and fully open source.

- **Native support**: Osound will run on OnoOS natively, as a first-class app, with its media keys, system media controls, close behavior and updates working there like on the other computers.
- **Optional install with the system**: OnoOS's installer will have an Osound checkbox, unticked by default, to install Osound at the same time as the system. Nothing is installed unless you tick it, and it can be uninstalled like any other app afterwards.
- **When**: OnoOS is at an early planning stage and has no bootable image yet, so this comes once OnoOS can install and run applications. Progress is followed on the [OnoOS roadmap](https://github.com/On55db-F/OnoOS/blob/main/ROADMAP.md).

## Later

More items will be added later.
