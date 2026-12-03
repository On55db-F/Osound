# Osound

**Free music streaming, with no ads and no tracking, built to save your battery.**

Osound is an open-source music app for Android and iOS (iOS is a pre-release for testing). Search for any song, build your playlists and listen in the background, without an account, without ads and without anyone watching what you listen to.

> **Early version.** Osound is a young project (version 0.7). Search, playback, the library, settings and built-in updates work. The iOS version is a first pre-release: same features as Android, but still being tested. The music comes from YouTube, which regularly changes the way it serves it, so a track may sometimes fail to play. See [Current status](#current-status).

---

## Why Osound?

- **100% free.** No subscription, no premium tier, no in-app purchases.
- **No ads.** Ever.
- **No data collected.** No account, no analytics, no crash reporting sent anywhere. Your favorites, history and playlists stay on your phone.
- **Easy on your battery.** Osound downloads each song in one short burst, then lets your phone's network rest. Songs you have already heard play again from your phone, with no network at all. It uses a near-black theme that saves power on OLED screens, and it stops using resources as soon as you pause.
- **Open source.** Anyone can read the code, check what it does and improve it.

## Features

- **Search** songs, artists and albums, with instant results as you type.
- **Home screen** with your recently played tracks and recommendations.
- **Library**: favorites and your own playlists.
- **Now Playing** screen with large artwork, progress bar, shuffle and repeat.
- **Mini-player** that stays at the bottom of every screen.
- **Queue**: see and change what plays next.
- **Background playback**, with controls on the lock screen, in notifications and on Bluetooth devices (headphones, car).
- **Offline replay**: a song you listened to in full is kept on your phone (up to the size you choose) and plays again without the network. The start of the next song is downloaded ahead of time, so it starts instantly.
- **Settings**, simple by default, with an **advanced mode** for full control:
  - where the sound comes from: public Invidious/Piped servers (automatic), your own server, or YouTube directly;
  - listening history on or off, and how long it is;
  - audio cache size, and a button to empty it;
  - which updates you get;
  - **Your data**: a page that explains everything Osound stores on your phone, where, and what goes out (and what never does), with a button to delete each item or everything at once;
  - **Security**: private screen (hides Osound in recent apps and blocks screenshots; on iPhone it hides the app's content in the app switcher, since iOS doesn't let apps block screenshots) and the list of protections that are always on;
  - fewer animations (**Réduire les animations**);
  - the app version, at the bottom.
- **Built-in updates**: when you open Osound, it checks the official releases and, if there is a new version, says so in a small message; tap **Voir** to read its patch notes. One tap downloads the right file for your phone and installs it over the current app, keeping all your data. In Settings you choose which updates you get: all (default), minor, major, or manual (opens this page). On iPhone, the update is installed by SideStore in one tap (see [Install on iOS](#install-on-ios-pre-release)).
- **Smooth and light interface**: short animations that run once and stop (nothing keeps moving in the background, to save battery), a fast launch screen, and a **Réduire les animations** setting for instant screen changes.
- **Built-in diagnostics** (🐞 button on the Now Playing screen): if a song won't play, you can copy a short report and share it to help fix the problem. It never leaves your phone unless you share it yourself.

The app is in French.

## Screenshots

_Screenshots coming soon._

---

## Requirements

| | |
|---|---|
| **Android** | Android 7.0 (Nougat) or newer |
| **iOS** | iOS 15 or newer, iPhone and iPad (pre-release, installed for free with SideStore, see below) |
| **Internet** | Needed to search and play music |
| **Storage** | About 60 MB to download; keep about 200 MB free |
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

## Install on iOS (pre-release)

The iOS version is a **pre-release for testing**: it has the same features as the Android version and comes out at the same time, in the same release, but it hasn't been tested as much yet. Please report anything that doesn't work in an [issue](https://github.com/On55db-F/Osound/issues).

**Honest answer first.** Without the App Store, Apple only lets an app run on an iPhone if it is signed with an Apple ID, and a signature made with a free Apple ID lasts **7 days**. There is no way around that without paying Apple 99 € a year, and Osound won't ask you to. The simplest free solution is **SideStore**: a free, open-source app on your iPhone that installs Osound, renews it every week in the background and installs its updates. A computer is needed **once**, to install SideStore; after that, everything happens on the iPhone.

### One-time setup (about 15 minutes, with a computer)

1. On the iPhone, install **LocalDevVPN** from the App Store (free). SideStore uses it to talk to the iPhone itself; nothing leaves your phone. Open it, tap **Connect** and allow the VPN.
2. On a computer (Windows, Mac or Linux), install **[iloader](https://iloader.app)** (on Windows, also install iTunes). Connect the iPhone with a cable, tap **Trust** on the iPhone, sign in with your Apple ID in iloader and choose **SideStore (Stable)**. iloader installs SideStore and its pairing file. You can unplug and forget the computer.
3. On the iPhone: **Settings → General → VPN & Device Management**, tap your Apple ID and **Trust**. Then **Settings → Privacy & Security → Developer Mode**, turn it on, restart and confirm.
4. Open SideStore, go to **Sources**, tap **+** and paste this address: `https://github.com/On55db-F/Osound/releases/latest/download/osound-sidestore.json`. Osound appears: tap **Install**.

### Then, every day: nothing special

- **Renewal**: SideStore renews Osound (and itself) before the 7 days are up, in the background, as long as LocalDevVPN is connected. To check, open SideStore → **My Apps**: the counter next to Osound goes back to **7 days** after a refresh (tap it to refresh by hand). If you ever see "App not available" or "Unable to verify integrity", open LocalDevVPN, then SideStore, and tap the counter.
- **Updates**: when a new version is out, Osound shows it at startup. Tap **Mettre à jour**: SideStore opens and installs it over the current app, keeping your favorites, playlists, history and settings. SideStore also shows the update in its own list.
- **Free Apple ID limits**: 3 sideloaded apps at a time (SideStore counts as one) and 10 new app IDs per week.

_Prefer another tool?_ AltStore or Sideloadly also work: download `osound-vX.Y.Z-ios.ipa` from the [Releases page](https://github.com/On55db-F/Osound/releases/latest) and install it with them. AltStore can use the same source link.

---

## Current status

| What | Status |
|---|---|
| Search, artwork, home screen | ✅ Works |
| Favorites, playlists, history | ✅ Works |
| Playback | ✅ Works, through Invidious/Piped servers (a track may sometimes fail when YouTube changes something) |
| Offline replay and battery savings | ✅ Works |
| Built-in updates | ✅ Works |
| Full Settings screen | ✅ Works |
| iOS version | 🧪 Pre-release, same features as Android, being tested |

If a song doesn't play, open the **Now Playing** screen, tap **🐞**, copy the report and share it in an [issue](https://github.com/On55db-F/Osound/issues). It helps a lot.

## Where does the music come from?

Osound currently gets its music from YouTube Music, through the same public interface the official apps use. This has two consequences:

- **It can break** when YouTube changes something. Updates usually fix it.
- **It is not allowed on official app stores.** YouTube's terms don't allow this kind of app, which is why Osound is distributed here as a free download.

To play the sound, Osound can go through **Invidious** or **Piped** servers, free and open-source projects that handle YouTube's restrictions on their side. By default, Osound picks public servers from their official lists. You can also enter your own server in **Settings** (gear icon on the home screen). Public servers come and go, so if playback fails, try again later or use another server.

Osound is built so the music source can be swapped. Other, fully open sources (free music libraries, your own music server, files on your phone) may be added later.

## Why not on the Play Store?

Because of where the music comes from (see above), Google Play and the App Store would reject Osound. Downloading it from this page is safe: both the Android and the iOS versions are built automatically from the public source code you can read here.

## Privacy

- No account, no sign-in.
- No analytics, no advertising, no crash reporting services.
- Your favorites, history and playlists are stored only on your phone. They are not included in cloud backups (Google or iCloud), nor copied to a new phone.
- You can turn the listening history off, and delete any stored data, in **Settings → Vos données**. That page also lists every server Osound talks to and why.
- The only connections Osound makes are to fetch music and artwork: YouTube Music, and the Invidious/Piped server used for the sound (it sees which songs you play, like YouTube does). You can choose that server, or turn it off, in Settings.
- When you open the app, Osound asks GitHub for the list of official releases (nothing about you is sent). Set updates to **Manuel** in Settings to turn this off.

---

## Contributing

Developers, bug reports and ideas are welcome. Build instructions, architecture and project rules are in [CONTRIBUTING.md](CONTRIBUTING.md). Version history is in [CHANGELOG.md](CHANGELOG.md), and what comes next in [ROADMAP.md](ROADMAP.md).

## License

Osound is free software under the [GNU AGPL-3.0](LICENSE) license.
