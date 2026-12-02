# Changelog

Format: `MAJOR.MINOR.PATCH`
- **Major** (`1.0.0`): big overhaul or breaking change.
- **Minor** (`0.1.0`): new features.
- **Patch** (`0.0.1`): fixes and small tweaks.

To bump the version: `./tool/version.sh major|minor|patch`.
Each version merged into `main` produces a `vX.Y.Z` release with the APK.

## [0.1.1] - 2026-12-02

- Playback: Osound now downloads the audio itself, in 512 KB chunks, instead of letting the native player open a single long request that YouTube throttles or cuts (likely cause of the endless loading).
- Playback: if a track stays stuck for 15 s without receiving data, Osound switches to another method (up to 3 attempts per track, the last one with direct playback), then shows an error instead of loading forever.
- Diagnostics: the "Now Playing" screen shows the current step while loading; the 🐞 button and the "Details" button on errors open the full log, which can be copied. It stays in memory on the phone, nothing is sent.
- Android: audio decoding on the DSP ("audio offload") disabled to rule out another possible cause of blocking.
- Repository: code comments, README, changelog and tooling switched to English. The app's user-facing text stays in French.

## [0.1.0] - 2026-12-02

- First version: home, search, library, playlists, full-screen player, mini-player, background playback.
- InnerTube audio source with 5 stream resolution strategies and a check of each URL before playback (endless-loading fix, still to be validated on a device).
