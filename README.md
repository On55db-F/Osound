# Osound

**Free music streaming, with no ads and no tracking, built to save your battery.**

Osound is an open-source music app for Android, iOS, Windows, Linux and macOS. Search for any song, build your playlists and listen in the background, without an account, without ads and without anyone watching what you listen to.

> **Version 2.0: Osound is now on computers too** (Windows, Linux, macOS), with the same features as on phones. Search, playback with infinite play and smooth transitions, themes, the library and its backup, playlist sharing, imports from other music apps, your own music files, sound settings (quality, normalization, equalizer, volume limiter), battery settings, presets and built-in updates work, on Android, iOS and computers. The music comes from YouTube, which regularly changes the way it serves it, so a track may sometimes fail to play. See [Current status](#current-status).

> [!IMPORTANT]
> **Help fund Osound Provider: €30 / $30 a month.**
> Today Osound plays music through public Invidious servers run by volunteers. More and more of them are blocked by YouTube or closed to apps, which is why a song sometimes refuses to play. **Osound Provider** would be a private Invidious server dedicated to Osound, hosted on a VPS at [Infomaniak](https://www.infomaniak.com/) in Switzerland (strong privacy, GDPR and Swiss FADP compliant, ISO-certified data centers), so playback stays reliable and as private as possible.
> - **Goal:** €30 or $30 per month, which covers the server.
> - **What it changes:** a server that answers Osound first, watched and fixed quickly when YouTube changes something. No server can promise 100 % uptime, but it would be far more reliable than today's public servers, and public servers stay as a backup.
> - **Privacy:** no account, no ads, no listening history kept on the server; Osound still collects nothing.
> - **How to help:** donation link coming soon. <!-- TODO: add the donation link (GitHub Sponsors, Ko-fi or Liberapay) -->
>
> Details in the [roadmap](ROADMAP.md#osound-provider-looking-for-funding).

---

## Why Osound?

- **100% free.** No subscription, no premium tier, no in-app purchases.
- **No ads.** Ever.
- **No data collected.** No account, no analytics, no crash reporting sent anywhere. Your favorites, history and playlists stay on your device.
- **Easy on your battery.** Osound downloads each song in one short burst, then lets your phone's network rest. Songs you have already heard play again from your phone, with no network at all. It uses a near-black theme that saves power on OLED screens, it stops using resources as soon as you pause, and it closes itself after 5 minutes in the background with nothing playing.
- **Open source.** Anyone can read the code, check what it does and improve it.

## Features

- **Search** songs, artists and albums, with instant results as you type.
- **Home screen** with your recently played tracks and recommendations.
- **Library**: favorites and your own playlists.
- **Share a playlist**: open a playlist and tap the share button. Send it as a text (a readable list of the songs, to paste in any message app) or as a small file. Whoever gets it opens it in Osound with **Library → + → Import a playlist**. No link and no server: it goes straight from you to them.
- **Import playlists from other apps** (**Library → + → Import a playlist**):
  - a **link** to a public playlist on YouTube Music, YouTube, Deezer, Spotify or Apple Music, pasted as is (Spotify only shows the first 100 songs of a playlist this way: use an export file for longer ones);
  - an **export file**: CSV or JSON from export tools such as Exportify, TuneMyMusic or Soundiiz (Spotify, Deezer, Apple Music, Tidal…), your Spotify account data download, Apple Music's **File → Library → Export Playlist** (text or XML), or an M3U playlist;
  - or a simple list, one song per line ("Artist - Title").

  Osound finds each song with its search and shows the ones it couldn't find, with a button to copy that list. You can stop at any time and keep what was found.
- **Your own music files**: **Library → On this device** plays songs stored on your phone or computer, offline, together with everything else (favorites, playlists, queue, lock screen). Pick them in your phone's file picker: Osound keeps its own copy, so it needs no permission to read your storage. Removing a song from Osound never touches the original file.
- **Backup and transfer**: save your favorites, playlists, history and settings to one file, and restore it on this device or another one, phone or computer (Settings → Library). The file stays with you: no account, no server. What's restored is added to what's already there; nothing is deleted.
- **Now Playing** screen with large artwork, progress bar, shuffle and repeat, a like button and an **add to playlist** button. Swipe it down to close it.
- **Mini-player** that stays at the bottom of every screen, with a **like** button (press and hold it to save the song to a playlist), a **repeat** button (off → repeat all → repeat one) and play/pause. Swipe it left or right to change song, tap or swipe it up to open the full player.
- **Easy navigation**: Home, Search, Library and Settings in the bottom bar. Swipe left or right to move between them; each one keeps its place. Tap the current tab to go back to its first screen, then to the top.
- **Queue**: see and change what plays next.
- **Infinite play**: when the queue ends, Osound keeps going with similar songs (same genre, mood and artists) that you haven't heard yet in this session, instead of starting the same list again. It works from anything you play: one song, an album, a playlist, Recommendations or Recently played. "Repeat all" and "Repeat one" still do what they say, and Settings → Playback turns infinite play off.
- **Smooth transitions**: the end of a song fades into the next one (crossfade, 6 seconds by default, adjustable), and play, pause and skip fade in and out gently instead of cutting. On by default, in Settings → Sound → Transitions. Songs of the same album that follow each other are never crossfaded, so live albums and DJ mixes stay seamless.
- **Themes** (Settings → General → Theme): the classic dark theme, your own colors (any accent, dark or light background), a theme that follows the playing song's artwork, or a background picture with the app's colors taken from it: cherry blossoms, a starry night, northern lights, a sunset, the ocean, misty mountains, or your own photo (it stays on your phone). Colors are checked so text always reads well, and pictures are drawn once, so themes cost no extra battery.
- **Background playback**, with controls on the lock screen, in notifications and on Bluetooth devices (headphones, car). On Android, the notification also has a **like** button and a **repeat** button, and shows the Osound logo (also for songs without artwork).
- **Offline replay**: a song you listened to in full is kept on your phone (up to the size you choose) and plays again without the network. The start of the next song is downloaded ahead of time, so it starts instantly.
- **Sound settings**:
  - **Audio quality**: Automatic (follows your connection speed), Max, High, Medium or Low;
  - **Volume normalization**: every song at the same loudness, no jump between a quiet and a loud one;
  - **Equalizer** with presets and your own curve (Android; not possible yet with the iPhone player);
  - **Volume limiter**: a cap on Osound's output level, plus where to find your phone's own hearing protection.
- **Battery settings**: choose when Osound stops once it's out of sight: after 5 minutes with nothing playing (default), when you close its window, or as soon as it leaves the screen.
- **Settings presets**: Battery saver, Performance and Compatibility in one tap, three presets of your own (sound, battery, transitions and theme), and export / import as a file to move them to a new phone or share them. Nothing goes through a server.
- **4 languages**: English, French, Spanish and German. Osound asks which one you want the first time you open it (your phone's language is already selected), and you can change it any time in Settings.
- **Settings**, simple by default, with an **advanced mode** for full control:
  - the app language;
  - where the sound comes from: PipePipe (recommended, Android), public Invidious servers (Automatic classic), your own server, or YouTube directly;
  - listening history on or off, and how long it is;
  - audio cache size, and a button to empty it;
  - which updates you get;
  - **Your data**: a page that explains everything Osound stores on your phone, where, and what goes out (and what never does), with a button to delete each item or everything at once;
  - **Security**: private screen (hides Osound in recent apps and blocks screenshots; on iPhone it hides the app's content in the app switcher, since iOS doesn't let apps block screenshots) and the list of protections that are always on;
  - fewer animations (**Reduce animations**);
  - the app version, at the bottom.
- **Built-in updates**: when you open Osound, it checks the official releases and, if there is a new version, says so in a small message; tap **View** to read its patch notes. One tap downloads the right file for your phone and installs it over the current app, keeping all your data. In Settings you choose which updates you get: all (default), minor, major, or manual (opens this page). On iPhone, the update is installed by SideStore in one tap (see [Install on iOS](#install-on-ios)).
- **Smooth and light interface**: short animations that run once and stop (nothing keeps moving in the background, to save battery): play and pause morph into each other, the repeat arrows turn once, the shuffle arrows cross over, the heart pops when you like a song, menus open from the button you tapped. A fast launch screen, and a **Reduce animations** setting for instant screen changes.
- **Built-in diagnostics** (🐞 button on the Now Playing screen): if a song won't play, you can copy a short report and share it to help fix the problem. It never leaves your phone unless you share it yourself.

The app is available in English, French, Spanish and German. The diagnostics report (🐞) stays in French, since it is meant for bug reports.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="200" alt="Home screen with recently played songs and recommendations"><br><sub><b>Home</b></sub></td>
    <td align="center"><img src="docs/screenshots/search.png" width="200" alt="Search results"><br><sub><b>Search</b></sub></td>
    <td align="center"><img src="docs/screenshots/now-playing.png" width="200" alt="Now Playing screen with artwork and controls"><br><sub><b>Now Playing</b></sub></td>
    <td align="center"><img src="docs/screenshots/playlist.png" width="200" alt="A playlist in the library"><br><sub><b>Playlist</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/settings-1.png" width="200" alt="Settings, first part"><br><sub><b>Settings</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings-2.png" width="200" alt="Settings, second part"><br><sub><b>Settings</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings-3.png" width="200" alt="Settings, third part"><br><sub><b>Settings</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings-4.png" width="200" alt="Settings, fourth part"><br><sub><b>Settings</b></sub></td>
  </tr>
</table>

<sub>Screenshots taken on Android with version 1.2.0, in English.</sub>

---

## Requirements

| | |
|---|---|
| **Android** | Android 7.0 (Nougat) or newer |
| **iOS** | iOS 15 or newer, iPhone and iPad (installed for free with SideStore; no computer needed on iOS 27+, see below) |
| **Windows** | Windows 10 or 11, 64-bit |
| **Linux** | 64-bit (x86_64) desktop from 2022 or newer (Ubuntu 22.04, Debian 12, Fedora 36, Linux Mint 21 or later) |
| **macOS** | macOS 12 (Monterey) or newer, Apple Silicon or Intel |
| **Internet** | Needed to search and play music |
| **Storage** | About 60 MB to download on phones, 40 to 150 MB on computers; keep about 200 MB free |
| **Account** | None needed |

Osound works on phones and tablets, on all common Android processors (ARM 32-bit, ARM 64-bit and x86_64).

## Install on Android

Osound is not on the Google Play Store (see [Why not on the Play Store?](#why-not-on-the-play-store)). You install it directly from this page:

1. On your Android phone, open the **[Releases page](https://github.com/On55db-F/Osound/releases/latest)**.
2. Under **Assets**, tap the file named **`osound-vX.Y.Z.apk`** to download it. (The files ending in `-arm64-v8a`, `-armeabi-v7a` or `-x86_64` are smaller versions for one type of processor; the app uses them for its own updates. If unsure, take the one without a suffix.)
3. Open the downloaded file (from your notifications or your **Downloads** folder).
4. If Android asks, allow your browser or file manager to **install unknown apps**, then go back and tap **Install**.
5. Open **Osound** from your home screen. That's it.

**To update**, nothing to do: when a new version is out, Osound offers it when you open the app. Tap **Installer**, confirm, and the new version replaces the old one. Your favorites, playlists, history and settings are kept. The first time, Android asks you to allow Osound to **install unknown apps**.

**Coming from version 0.4.0 or older?** Those versions were each signed with a different key, so Android can't update them in place. Uninstall the old version once, then install the latest one from this page. From then on, updates happen inside the app.

**To uninstall**, remove it like any other app. Everything Osound stored is removed with it.

## Install on iOS

The iOS version has the same features as the Android version (except the equalizer, which the iPhone player doesn't allow yet) and comes out at the same time, in the same release. It is not on the App Store and never will be (see below), and this is the best free way there is. Please report anything that doesn't work in an [issue](https://github.com/On55db-F/Osound/issues).

**Honest answer first.** Outside the App Store, Apple only lets an app run on an iPhone if it is signed with an Apple ID, and a signature made with a free Apple ID lasts **7 days**. Nobody can remove that limit for free: only Apple's paid developer program (99 € a year) does, and Osound won't ask you to pay. What Osound does instead: **SideStore** (free, open source) installs Osound, and an iPhone **Shortcuts automation** renews it every night, so you never have to think about the 7 days. On **iOS 27 or newer, no computer is needed at all**.

> **Easiest: open the install page on your iPhone, in Safari: [on55db-f.github.io/Osound](https://on55db-f.github.io/Osound/).** Each step is one button (install LocalDevVPN, install SideStore, install Osound in one tap, set up the automatic renewal). The steps below are the same, in writing.

### Which setup for your iPhone?

| Your iPhone | Computer needed? | How |
|---|---|---|
| **iOS 27 or newer** | **No** | SideInstaller installs SideStore directly on the iPhone (step 2a) |
| iOS 17.4 to 26.x | Once, about 10 minutes | iloader installs SideStore from a computer (step 2b) |
| iOS 15 to 17.3 | Once | iloader (step 2b); on iOS 15 to 17.0, TrollStore also works and never expires |

To see your version: **Settings → General → About → iOS Version**.

### One-time setup

1. **LocalDevVPN** (free, on the App Store): install it, open it, tap **Connect** and allow the VPN. It lets SideStore talk to the iPhone itself; nothing leaves your phone. Leave it connected.
2. **Install SideStore**, with one of these:
   - **2a. iOS 27 or newer, no computer:** on the iPhone, open **[sideinstaller.net](https://sideinstaller.net)** (the only official site, together with its GitHub page) and install **SideInstaller**. Open it, choose **SideStore**, sign in with your Apple ID (kept on the phone), and type the pairing code it shows into the prompt that iOS opens in Settings. SideInstaller then installs SideStore.
   - **2b. iOS 17.4 to 26.x, with a computer once:** on a computer (Windows, Mac or Linux), install **[iloader](https://iloader.app)** (on Windows, also iTunes). Connect the iPhone with a cable, tap **Trust**, sign in with your Apple ID in iloader and choose **SideStore (Stable)**. Then unplug and forget the computer.
3. On the iPhone: **Settings → General → VPN & Device Management**, tap your Apple ID and **Trust**. Then **Settings → Privacy & Security → Developer Mode**, turn it on, restart and confirm.
4. **Install Osound:** open SideStore, go to **Sources**, tap **+** and paste `https://github.com/On55db-F/Osound/releases/latest/download/osound-sidestore.json`. Osound appears: tap **Install**.
5. **Automatic renewal (do it once, takes 1 minute):** open the **Shortcuts** app → **Automation** → **+** → **Time of Day**, choose **3:00**, **Daily**, and **Run Immediately** (not "after confirmation"). As the action, search for **SideStore** and pick **Refresh All Apps**. Done: every night, SideStore renews Osound (and itself) for 7 more days, as long as LocalDevVPN is connected.

### Then, every day: nothing to do

- **Renewal is automatic** (step 5). To check it, open SideStore → **My Apps**: the counter next to Osound is back to **7 days** after a refresh. Osound also shows the date in **Réglages → Mises à jour**, and warns you at startup if the signature expires within 2 days (the **Renouveler** button opens SideStore). If you ever see "App not available" or "Unable to verify integrity", connect LocalDevVPN, open SideStore and tap the counter.
- **Updates**: when a new version is out, Osound shows it at startup. Tap **Mettre à jour**: SideStore installs it over the current app, keeping your favorites, playlists, history and settings.
- **Free Apple ID limits**: 3 sideloaded apps at a time (SideStore counts as one) and 10 new app IDs per week. If you sideload many apps, **LiveContainer** (installable from SideInstaller or iloader) runs them all in one slot.

### Other options, and why they're not the default

| Option | Computer | Renewal | Cost | Verdict |
|---|---|---|---|---|
| **SideStore + Shortcuts** (above) | None on iOS 27+, once before | Automatic, every night | Free | ✅ Recommended |
| **TrollStore** | Usually none | Never expires | Free | ✅ Only on iOS 14.0 to 16.6.1, 16.7 RC and 17.0 (Apple closed the flaw after) |
| AltStore Classic | Needs the computer on the same Wi-Fi to renew | Semi-automatic | Free | Works, but SideStore does the same without the computer |
| Sideloadly | Every 7 days | Manual | Free | Works, but you reinstall every week |
| AltStore PAL (EU, Japan, Brazil) | None | Never expires | 99 €/year for the developer | Not possible for a free project: needs Apple's paid program and Apple's approval (notarization) |
| Paid signing services (UDID registration) | None | Yearly | About 20 €/year for you | Legal if they use their own developer account, but not free. Avoid the "free certificate" sites: they use stolen enterprise certificates that Apple revokes, and they can see what you install |
| Web app (Safari "Add to Home Screen") | None | Never expires | Free | Not possible for Osound: Safari blocks direct access to the music servers and cuts playback in the background |
| TestFlight public link | None | Each build lasts 90 days, updates in Apple's TestFlight app | 99 €/year for the developer | Closest to an APK (one link, one tap), but every build goes through Apple's review, which is likely to refuse an app streaming from YouTube |
| Ad Hoc (web install link) | None | 1 year | 99 €/year for the developer | One-tap install from Safari, but each iPhone must be registered first (its UDID), 100 iPhones per year at most |

The `.ipa` file is also on the [Releases page](https://github.com/On55db-F/Osound/releases/latest) (`osound-vX.Y.Z-ios.ipa`) for any other tool.

---

## Install on a computer

Osound for **Windows, Linux and macOS** has the same features, settings and presets as on phones, except the equalizer (Android only for now). Every release has the computer versions next to the phone ones, on the **[Releases page](https://github.com/On55db-F/Osound/releases/latest)**, under **Assets**.

They are not signed by Microsoft or Apple (that costs money every year, and Osound stays free), so your system warns you the first time. The steps below say exactly what to click. The files are built automatically from the public source code on this page.

### Windows

**Installer (recommended)**

1. Download **`osound-vX.Y.Z-windows-setup.exe`**.
2. Open it. If Windows shows **"Windows protected your PC"**, click **More info**, then **Run anyway**.
3. Follow the steps (no administrator password needed: Osound is installed for your user only).
4. Open **Osound** from the Start menu.

**To uninstall**, go to **Settings → Apps → Installed apps**, find Osound and choose **Uninstall**. This also removes your library and settings from this computer: save a backup first (Settings → Library) if you want to keep them.

**Portable version** (nothing to install): download **`osound-vX.Y.Z-windows-portable.zip`**, right-click it, **Extract All**, then open **`osound.exe`** in the extracted **Osound** folder. You can keep the folder anywhere, even on a USB stick. Your library and settings are kept in your Windows user profile, not in the folder.

### Linux

1. Download **`osound-vX.Y.Z-linux-x86_64.AppImage`**.
2. Right-click it, open **Properties → Permissions**, and tick **Allow executing file as program** (the wording depends on your desktop).
3. Double-click it to start Osound.

Everything Osound needs is inside that one file. If it doesn't start, your distribution may lack **FUSE**: install the package **fuse** (or **libfuse2**) from your software center, then try again. Osound works with your desktop's media controls and media keys (MPRIS).

### macOS

1. Download **`osound-vX.Y.Z-macos.dmg`** and open it.
2. Drag **Osound** onto the **Applications** folder.
3. Open Osound from **Applications**. macOS says it **can't verify** the app: click **Done** (or **OK**).
4. Open **System Settings → Privacy & Security**, scroll down to **Security**, and click **Open Anyway** next to the message about Osound. Confirm with your password or Touch ID.
5. Osound opens. From now on it opens normally.

This is needed because Osound is not signed by Apple (Apple's developer program costs 99 € a year). Each new version asks once again. On older macOS versions (12 to 14), you can instead **right-click Osound → Open**, then **Open**.

**To uninstall**, drag Osound from **Applications** to the Trash.

### OnoOS (planned)

Osound will be natively compatible with **[OnoOS](https://github.com/On55db-F/OnoOS)**, the open-source, telemetry-free operating system also made by On55db. When you install OnoOS, an **optional checkbox** (unticked by default) will let you install Osound at the same time. OnoOS is still at an early planning stage, with no version to install yet: see the [roadmap](ROADMAP.md#onoos).

### Using Osound on a computer

- **Media keys and system controls**: play/pause, next and previous work from your keyboard, the Windows media overlay, your Linux desktop's media widget, or the macOS Control Center and menu bar.
- **Closing the window** (Settings → Battery → In the background): by default, closing the window while music plays keeps the music going (the window is minimized; on macOS, click the Dock icon to bring it back), and closing it with nothing playing quits Osound. You can also choose to quit whenever the window is closed, or to stop as soon as it is minimized.
- **Move your library** between your phone and your computer: in **Settings → Library**, save a backup file on one device, send it to the other (cable, cloud drive, email to yourself…), and restore it there. Settings preset files move the same way.
- **Updates**: Osound tells you when a new version is out. **Download** opens the release page: take the file for your system and install it over the current version (on macOS, drag it to Applications again and replace). Your library and settings are kept.
- **Not on computers yet**: the equalizer, and the private screen option. Sharing a playlist on Windows and Linux copies it as text (or saves it to a file), since those systems have no share menu for apps.

## Current status

| What | Status |
|---|---|
| Search, artwork, home screen | ✅ Works |
| Favorites, playlists, history | ✅ Works |
| Playlist sharing, imports from other apps, your own music files | ✅ Works (new in 1.2: please report any file or link that doesn't import) |
| Playback | ✅ Works, through PipePipe on Android, or Invidious servers (a track may sometimes fail when YouTube changes something) |
| Offline replay and battery savings | ✅ Works |
| Built-in updates | ✅ Works |
| Full Settings screen | ✅ Works |
| English, French, Spanish, German | ✅ Works |
| Audio quality, normalization, volume limiter, close behavior, presets | ✅ Works |
| Equalizer | ✅ Works on Android; not available on iPhone and computers yet |
| iOS version | ✅ Released, same features as Android (installed with SideStore) |
| Computer versions (Windows, Linux, macOS) | ✅ New in 2.0, same features as phones except the equalizer: please report anything that doesn't work |
| OnoOS | 🗓️ Planned: native support and an optional checkbox to install Osound with OnoOS (OnoOS is at an early planning stage) |

If a song doesn't play, open the **Now Playing** screen, tap **🐞**, copy the report and share it in an [issue](https://github.com/On55db-F/Osound/issues). It helps a lot.

## Where does the music come from?

Osound currently gets its music from YouTube Music, through the same public interface the official apps use. This has two consequences:

- **It can break** when YouTube changes something. Updates usually fix it.
- **It is not allowed on official app stores.** YouTube's terms don't allow this kind of app, which is why Osound is distributed here as a free download.

To play the sound, Osound uses **PipePipe** on Android by default: its extractors (based on NewPipe, free and open-source) find the sound right on your phone. If PipePipe fails twice for a song, Osound falls back to public **Invidious** servers, a free and open-source project that handles YouTube's restrictions on its side. On iPhone and computers, Invidious servers are used. You can also enter your own Invidious server in **Settings** (last tab of the bottom bar). Public servers come and go, so if playback fails, try again later or use another server. Search, artwork and song details always come from YouTube Music.

Your own music files (**Library → On this device**) don't come from YouTube at all: they play straight from your phone or computer.

Osound is built so the music source can be swapped. Other, fully open sources (free music libraries, your own music server) may be added later.

## Why not on the Play Store?

Because of where the music comes from (see above), Google Play and the App Store would reject Osound. Downloading it from this page is safe: both the Android and the iOS versions are built automatically from the public source code you can read here.

## Privacy

- No account, no sign-in.
- No analytics, no advertising, no crash reporting services.
- Your favorites, history and playlists are stored only on your phone. They are not included in cloud backups (Google or iCloud), nor copied to a new phone.
- You can turn the listening history off, and delete any stored data, in **Settings → Your data**. That page also lists every server Osound talks to and why.
- The only connections Osound makes are to fetch music and artwork: YouTube Music, YouTube itself for the sound when PipePipe finds it on Android, and the Invidious server used for the sound when PipePipe isn't used or fails (it sees which songs you play, like YouTube does). You can choose that server, or turn it off, in Settings.
- Settings presets are exported to a file that you save yourself; Osound never uploads them.
- Sharing a playlist goes through your phone's share menu, to whoever you choose: no Osound server is involved. Songs from your own files are shared by title and artist only, never by file name.
- Importing a playlist from a file reads it on your phone. Importing from a link asks first, then reads that one public page once, from the service in the link (Deezer, Spotify, Apple Music or YouTube Music), like a browser would, without any account. The songs are then found with the same search as the Search tab.
- Your own music files are copied into Osound's private storage on your phone and never sent anywhere.
- When you open the app, Osound asks GitHub for the list of official releases (nothing about you is sent). Set updates to **Manuel** in Settings to turn this off.

---

## Contributing

Developers, bug reports and ideas are welcome. Build instructions, architecture and project rules are in [CONTRIBUTING.md](CONTRIBUTING.md). Version history is in [CHANGELOG.md](CHANGELOG.md), and what comes next in [ROADMAP.md](ROADMAP.md).

## License

Osound is free software under the [GNU AGPL-3.0](LICENSE) license.
