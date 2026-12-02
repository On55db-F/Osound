# Roadmap

What's planned for Osound, in order of priority. Done items move to [CHANGELOG.md](CHANGELOG.md).

## 1. Second basic optimization pass (last of the basic passes)

Finish the groundwork started in v0.3.0 (disk cache, next-track prefetch, shared connections), still without changing any feature or audio quality:

- Less battery use during playback and at rest.
- Shorter wait before the first sound of each track.
- Measured on a real device with the 🐞 diagnostics log.

## 2. Built-in updater

Update Osound from inside the app, without going back to GitHub each time:

- Checks the official releases of [On55db-F/Osound](https://github.com/On55db-F/Osound/releases) for a newer version.
- Downloads the new APK and installs it over the current app (Android's normal update flow), so there is nothing to uninstall or reinstall.
- Keeps all user data: favorites, playlists, history, settings and cache.
- Cleans up after itself: the downloaded APK and leftovers from the previous version are removed once the update is done.
- Only installs releases from the official repository, signed with the same key as the installed app.

## 3. A real Settings screen

- **Basic settings**: the essentials, simple and clear.
- **Advanced mode**: a very complete set of settings for those who want full control.
- **Your data**: notes explaining what Osound stores, where it is stored, and where it goes (or doesn't).
- **Security layer**: hardening of the app and of the settings that affect it.
- At the bottom of the settings: the app version and "By On55db".

## 4. iOS pre-release

A first iOS version, released as a pre-release for testing.

## 5. Smoother, more intuitive interface

- Better animations and a smoother interface.
- More intuitive and less intrusive.
- Fast splash screen at launch, with "By On55db" and the app version under the logo.

---

More items will be added later.
