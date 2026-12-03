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

## Next

Ordered by priority. Items that others depend on come first: languages before new screens multiply the texts to translate, the audio and battery settings before the presets that bundle them, the backup file format before sharing and importing. Anything that sends data outside Osound is off by default and explained before it is turned on.

### 1. Languages

- Osound in English, French, Spanish and German.
- On first launch, a language screen (in place of the player) asks which language to use; it can be changed later in the basic Settings.

### 2. App close behavior (battery)

- Default: when Osound is in the background and nothing plays, it stops after 5 minutes.
- Other choices: stop the app completely when its window is closed, or as soon as it leaves the screen.

### 3. Audio quality

- Automatic (follows the measured connection speed), Max, High, Medium, Low.

### 4. Volume normalization

- Tracks play at the same loudness, no jump between a quiet and a loud song.

### 5. Equalizer

- Bands and presets, applied on the device.

### 6. Volume limiter

- A cap on Osound's output level, set by the user.
- Honest limit: an app can't measure the real loudness in your ears (dB SPL); that depends on the headphones and needs calibrated hardware (like Pixel Buds or the system "sound dose" feature of some phones). Osound can limit its own digital output level (in dBFS, the same on every device and every output), and show the system's sound-dose warnings where the OS provides them.

### 7. Settings presets

- Ready-made presets: battery saver, performance, compatibility.
- Three custom presets (#1, #2, #3).
- Export and import presets as a file: nothing is stored on a server, so this is how to move them to a new phone or share them with the community.

### 8. Backup and local transfer

- Save the library (favorites, playlists, history, settings) to a file and restore it on another phone. Local only, no account, no server.

### 9. Playlist sharing and export

- Share an Osound playlist (file or link-free text) and open one shared by someone else; built on the backup file format.

### 10. Import playlists from other services

- Bring playlists from other music apps (from their export files or public playlist links).

### 11. Local player

- Play music files stored on the phone, in the same library.

### 12. Podcasts

- Search, subscribe and listen to podcasts (public RSS feeds), with resume where you stopped.

### 13. Privacy proxy

- Hide the user's real IP address from YouTube Music and the Invidious/Piped servers, without slowing loading or costing battery.
- Automatic: a community proxy (Piped/Invidious proxies or volunteer-run servers), chosen by availability, speed and latency.
- Personal: the user's own proxy server.
- Direct connection: no extra protection (today's behavior).
- The "Vos données" page will say who sees what in each mode.

### 14. YouTube account sync

- Optional sign-in with a YouTube account to sync playlists, recent plays and more, both ways.
- Off by default, with a clear notice before sign-in: more data (account, listening activity) goes to YouTube.

### 15. Discord Rich Presence

- Show what you're listening to on Discord.
- Off by default; turning it on shows a notice and asks for confirmation, because the track and artist then leave Osound and are sent to Discord.

### 16. Jam

- Listen together: several people share one queue in real time.

### 17. MCP

- An MCP server so an AI assistant can control Osound (search, play, queue, playlists) on the user's request.

## Later

More items will be added later.
