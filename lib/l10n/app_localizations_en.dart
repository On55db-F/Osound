// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get clear => 'Clear';

  @override
  String get retry => 'Retry';

  @override
  String get create => 'Create';

  @override
  String get continueAction => 'Continue';

  @override
  String get actionView => 'View';

  @override
  String get actionDetails => 'Details';

  @override
  String get actionRenew => 'Renew';

  @override
  String get error => 'Error';

  @override
  String get options => 'Options';

  @override
  String get advanced => 'Advanced';

  @override
  String get languageScreenTitle => 'Choose your language';

  @override
  String get languageScreenNote => 'You can change it later in Settings.';

  @override
  String get language => 'Language';

  @override
  String get startupFailed =>
      'Osound couldn\'t start.\nClose the app and open it again.';

  @override
  String get notificationChannelName => 'Audio playback';

  @override
  String get notificationChannelDescription => 'Osound playback controls';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabLibrary => 'Library';

  @override
  String updatedTo(String version) {
    return 'Osound was updated to version $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Osound $version is available';
  }

  @override
  String signatureExpiresIn(String delay) {
    return 'Osound\'s signature expires $delay: renew it in SideStore.';
  }

  @override
  String get signatureExpired =>
      'Osound\'s signature has expired: renew it in SideStore.';

  @override
  String get delayExpired => 'expired';

  @override
  String delayHours(String hours) {
    return 'in $hours h';
  }

  @override
  String delayDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'in $days day',
    );
    return '$_temp0';
  }

  @override
  String get greetingNight => 'Good night';

  @override
  String get greetingDay => 'Hello';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get homeEmpty =>
      'Search for something to get started: what you play will show up here.';

  @override
  String get searchHint => 'Songs, artists…';

  @override
  String get searchPrompt => 'Search for a song or an artist';

  @override
  String get noResults => 'No results';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get likedSongs => 'Liked songs';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '$count song',
    );
    return '$_temp0';
  }

  @override
  String get playlist => 'Playlist';

  @override
  String get deletePlaylistTitle => 'Delete the playlist?';

  @override
  String deletePlaylistMessage(String name) {
    return '“$name” will be deleted from this device.';
  }

  @override
  String get noSongsYet => 'No songs yet';

  @override
  String get playAll => 'Play all';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get playlistNotFound => 'Playlist not found';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get playNext => 'Play next';

  @override
  String playingNext(String title) {
    return 'Playing next: $title';
  }

  @override
  String get addToQueue => 'Add to queue';

  @override
  String get addedToQueue => 'Added to queue';

  @override
  String get addToPlaylist => 'Add to a playlist';

  @override
  String get removeFromThisPlaylist => 'Remove from this playlist';

  @override
  String get addedToPlaylist => 'Added to the playlist';

  @override
  String get playlistNameHint => 'Playlist name';

  @override
  String get nothingPlaying => 'Nothing playing';

  @override
  String get nowPlaying => 'NOW PLAYING';

  @override
  String get queue => 'Queue';

  @override
  String get queueEmpty => 'The queue is empty';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get repeat => 'Repeat';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get playbackDiagnostics => 'Playback diagnostics';

  @override
  String get copy => 'Copy';

  @override
  String get diagnosticsCopied => 'Diagnostics copied';

  @override
  String get diagnosticsNote =>
      'Stays on your device: nothing is saved or sent. Copy it to report a problem. The log lines are in French, the developer\'s language.';

  @override
  String get diagnosticsEmpty => 'Nothing yet. Play a song.';

  @override
  String get loading => 'Loading…';

  @override
  String get playbackFailed => 'Playback failed. Tap for details.';

  @override
  String get errorNetwork =>
      'Can\'t connect. Check your network and try again.';

  @override
  String get errorServer =>
      'The music service isn\'t responding properly. Try again later.';

  @override
  String errorServerCode(String code) {
    return 'The music service isn\'t responding properly ($code). Try again later.';
  }

  @override
  String get errorParse =>
      'Unexpected response from the service. An app update may be needed.';

  @override
  String errorUnavailable(String detail) {
    return 'This song can\'t be played ($detail).';
  }

  @override
  String get errorNoServer =>
      'No playback server is answering right now: YouTube is blocking the public servers. Try again in a few minutes, or set your own Invidious server in Settings (Audio source).';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String playerError(String title, String message) {
    return '“$title”: $message';
  }

  @override
  String get installCancelled => 'Installation cancelled.';

  @override
  String get installConflict =>
      'Android refused the update: the installed version isn\'t signed with the official key. Install this version manually from GitHub (one last uninstall will be needed).';

  @override
  String get installStorage => 'Not enough storage space.';

  @override
  String get installFailed => 'Installation failed.';

  @override
  String downloadFailed(String detail) {
    return 'Download failed ($detail)';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'Unexpected error: $detail';
  }

  @override
  String installedVersion(String version) {
    return 'Installed version: $version';
  }

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get noReleaseNotes => 'No notes for this version.';

  @override
  String get updateKeepsData =>
      'Your favorites, playlists, history and settings are kept.';

  @override
  String get updateSideStoreKeepsData =>
      'SideStore will open and install the new version over the current app. Your favorites, playlists, history and settings are kept.';

  @override
  String downloadingPercent(String percent) {
    return 'Downloading… $percent %';
  }

  @override
  String get verifyingUpdate => 'Checking the file and its signature…';

  @override
  String get installingUpdate =>
      'Android will ask you to confirm the update. The app will close during the installation: open it again afterwards.';

  @override
  String get needsInstallPermission =>
      'To install the update, allow Osound to install apps (“Unknown sources”), then come back here and tap “Install”.';

  @override
  String get later => 'Later';

  @override
  String get skipThisVersion => 'Skip this version';

  @override
  String get allow => 'Allow';

  @override
  String get install => 'Install';

  @override
  String get viewOnGitHub => 'View on GitHub';

  @override
  String get updateAction => 'Update';

  @override
  String get updateErrorVersion => 'Can\'t read the app\'s version';

  @override
  String get updateErrorNoFile => 'No file for this device in this version';

  @override
  String updateErrorDownload(String detail) {
    return 'Download interrupted ($detail)';
  }

  @override
  String updateErrorInstall(String detail) {
    return 'Can\'t install ($detail)';
  }

  @override
  String get verifyMissing => 'Downloaded file not found';

  @override
  String get verifyCorrupt =>
      'The downloaded file is corrupted (different SHA-256 fingerprint)';

  @override
  String get verifyNotAnApp => 'This file isn\'t a valid Android app';

  @override
  String verifyNotOsound(String name) {
    return 'This file isn\'t Osound ($name)';
  }

  @override
  String verifyWrongVersion(String version) {
    return 'Unexpected version in the file ($version)';
  }

  @override
  String get verifyUnreadableSignature => 'Can\'t read the app\'s signature';

  @override
  String get verifySignatureMismatch =>
      'Signature differs from the installed app: update refused';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get channelAllShort => 'All versions';

  @override
  String get channelMinorShort => 'New features only';

  @override
  String get channelMajorShort => 'Major versions only';

  @override
  String get channelManualShort => 'Manual (no automatic check)';

  @override
  String get channelAll => 'All';

  @override
  String get channelMinor => 'Minor';

  @override
  String get channelMajor => 'Major';

  @override
  String get channelManual => 'Manual';

  @override
  String get channelAllDesc =>
      'Every new version, small fixes included (default)';

  @override
  String get channelMinorDesc =>
      'New features (0.6.0, 1.0.0…), without the small fixes (0.6.1)';

  @override
  String get channelMajorDesc => 'Only major versions (1.0.0, 2.0.0…)';

  @override
  String get channelManualDesc =>
      'No automatic check: the button opens the releases page on GitHub';

  @override
  String get upToDate => 'Osound is up to date';

  @override
  String get checkFailed => 'Can\'t check right now';

  @override
  String get skippedForgotten => 'This version will be offered again';

  @override
  String get updatesNoteIos =>
      'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. On iPhone, “Update” hands the new version to SideStore, which installs it over the current app and keeps your data.';

  @override
  String get updatesNoteAndroid =>
      'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. Before installing, the file is checked: SHA-256 fingerprint, package name, version and the same signing key as the installed app. Your favorites, playlists and settings are kept.';

  @override
  String get openReleasesOnGitHub => 'Open the releases on GitHub';

  @override
  String get checkForUpdate => 'Check for updates';

  @override
  String signatureValidUntil(String date, String delay) {
    return 'Signature valid until $date ($delay)';
  }

  @override
  String get signatureRenewHint =>
      'SideStore renews it on its own before it ends (LocalDevVPN connected). Tap to open SideStore and renew it.';

  @override
  String get addSideStoreSource => 'Add the Osound source to SideStore';

  @override
  String get addSideStoreSourceDesc =>
      'SideStore will show Osound and its updates, and renews the app\'s signature every 7 days.';

  @override
  String get unskipVersion => 'Stop skipping the skipped version';

  @override
  String unskipVersionDesc(String version) {
    return 'Version $version: it will be offered again';
  }

  @override
  String get audioSource => 'Audio source';

  @override
  String get sourceAutoLabel => 'Automatic classic';

  @override
  String get sourceManualUnset => 'My server (not chosen yet)';

  @override
  String sourceManualHost(String host) {
    return 'My server: $host';
  }

  @override
  String get sourceOffLabel => 'YouTube directly';

  @override
  String get serverAddressRefused =>
      'Address refused. It must start with https:// (http:// only for a server on your local network), with no username or password. Example: https://invidious.example.org';

  @override
  String serverSaved(String name) {
    return 'Server saved: $name';
  }

  @override
  String serverNotRecognized(String detail) {
    return 'Server not recognized: $detail';
  }

  @override
  String get instancesFetchFailed => 'Can\'t get the list right now';

  @override
  String instancesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances available',
      one: '$count instance available',
    );
    return '$_temp0';
  }

  @override
  String get audioSourceNote =>
      'Search and artwork come from YouTube Music. The sound is found by PipePipe on Android, or goes through an Invidious server, a free project that handles YouTube\'s protections on its side. Audio quality is the same either way.';

  @override
  String get sourceAutoTitle => 'Automatic classic';

  @override
  String get sourceAutoDesc =>
      'Secondary. Public Invidious instances, picked from their official list';

  @override
  String get sourceManualTitle => 'My server';

  @override
  String get sourceManualDesc =>
      'An Invidious instance you choose (your own, for example)';

  @override
  String get sourceOffTitle => 'Off';

  @override
  String get sourceOffDesc => 'YouTube directly, no server in between';

  @override
  String get instancesNotFetched => 'List not fetched yet';

  @override
  String instancesKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count known instances',
      one: '$count known instance',
    );
    return '$_temp0';
  }

  @override
  String get instancesAutoUpdated =>
      'The list is updated automatically every day';

  @override
  String lastInstance(String host) {
    return 'Last instance used: $host';
  }

  @override
  String get refreshList => 'Refresh the list';

  @override
  String get serverAddress => 'Server address';

  @override
  String get serverAddressHint => 'https://invidious.example.org';

  @override
  String get serverAddressHelper => 'The address of your Invidious instance';

  @override
  String get testAndSave => 'Test and save';

  @override
  String get audioSourcePrivacy =>
      'Privacy: the chosen server sees which songs you play and your IP address, like YouTube. Osound sends it nothing else.';

  @override
  String get decimalSeparator => '.';

  @override
  String sizeBytes(String value) {
    return '$value B';
  }

  @override
  String sizeKB(String value) {
    return '$value KB';
  }

  @override
  String sizeMB(String value) {
    return '$value MB';
  }

  @override
  String sizeGB(String value) {
    return '$value GB';
  }

  @override
  String get historySize => 'History size';

  @override
  String get clearHistoryTitle => 'Clear the history?';

  @override
  String get clearHistoryMessage =>
      'The list of recently played songs will be deleted.';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get clearAudioCacheTitle => 'Empty the audio cache?';

  @override
  String get clearAudioCacheMessage =>
      'Songs already downloaded will be downloaded again next time you play them (the current song is kept).';

  @override
  String get emptyAction => 'Empty';

  @override
  String bytesFreed(String size) {
    return '$size freed';
  }

  @override
  String get maxAudioCacheSize => 'Maximum audio cache size';

  @override
  String cacheLimitChoice(String size, String count) {
    return '$size (about $count songs)';
  }

  @override
  String get resetSettingsTitle => 'Reset settings?';

  @override
  String get resetSettingsMessage =>
      'All settings go back to their default value. Your library, history, cache and language are kept.';

  @override
  String get resetAction => 'Reset';

  @override
  String get settingsWereReset => 'Settings reset';

  @override
  String get sectionPlayback => 'Playback';

  @override
  String get prefetchNext => 'Preload the next song';

  @override
  String get prefetchNextDesc =>
      'The start of the next song is downloaded along with the current one: it starts without waiting, without waking the radio once more.';

  @override
  String get listeningHistory => 'Listening history';

  @override
  String get listeningHistoryDesc =>
      'Keeps played songs for “Recently played” and recommendations. It stays on your device.';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get sectionStorage => 'Storage';

  @override
  String get audioCache => 'Audio cache';

  @override
  String audioCacheUsage(String used, String limit) {
    return '$used used of $limit. Songs played to the end replay without network.';
  }

  @override
  String get maxCacheSize => 'Maximum cache size';

  @override
  String maxCacheSizeDesc(String size) {
    return '$size. Bigger = more songs replayed without network (less battery and data).';
  }

  @override
  String get sectionPrivacy => 'Privacy and security';

  @override
  String get yourData => 'Your data';

  @override
  String get yourDataDesc =>
      'What Osound stores, where, and what leaves (or not)';

  @override
  String get security => 'Security';

  @override
  String get securityDescOn => 'Private screen on, protections active';

  @override
  String get securityDescOff =>
      'Private screen, YouTube session, protections active';

  @override
  String get sectionGeneral => 'General';

  @override
  String get reduceAnimations => 'Reduce animations';

  @override
  String get reduceAnimationsDesc =>
      'Screens change without animation. The phone\'s “Remove animations” setting does the same.';

  @override
  String get advancedMode => 'Advanced mode';

  @override
  String get advancedModeDesc => 'Shows every setting, for full control';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get resetSettingsDesc =>
      'Default values, without touching your library';

  @override
  String get privateScreen => 'Private screen';

  @override
  String get privateScreenDescIos =>
      'Hides Osound\'s content in the app switcher. iOS doesn\'t allow blocking screenshots. Doesn\'t change playback.';

  @override
  String get privateScreenDescAndroid =>
      'Hides Osound in recent apps and blocks screenshots. Doesn\'t change playback.';

  @override
  String get rememberSession => 'Remember the YouTube session';

  @override
  String get rememberSessionDesc =>
      'Keeps the anonymous visitor ID YouTube gives every app (7 days max). Off: it is deleted and a new one is requested at each launch (first search a bit slower).';

  @override
  String get alwaysOnProtections => 'Protections always on';

  @override
  String get protEncryptedTitle => 'Encrypted connections';

  @override
  String get protEncrypted =>
      'All Internet traffic goes over HTTPS. Unencrypted HTTP is only accepted for a server on your local network.';

  @override
  String get protUpdatesTitle => 'Verified updates';

  @override
  String get protUpdatesIos =>
      'Offered only from the official repository, and installed by SideStore with your confirmation.';

  @override
  String get protUpdatesAndroid =>
      'Only from the official repository, with a check of the SHA-256 fingerprint and the signing key. Android always asks for your confirmation.';

  @override
  String get protBackupTitle => 'No cloud backup';

  @override
  String get protBackupIos =>
      'Osound\'s data is excluded from iCloud and computer backups.';

  @override
  String get protBackupAndroid =>
      'Android neither backs up Osound\'s data to the cloud nor copies it to a new phone.';

  @override
  String get protTrackersTitle => 'No trackers';

  @override
  String get protTrackers =>
      'No advertising ID, no statistics, no account. Permissions kept to the bare minimum.';

  @override
  String get protSettingsTitle => 'Checked settings';

  @override
  String get protSettings =>
      'An unknown or damaged value is replaced with its default. A server address is checked (no username or password in it).';

  @override
  String get protLogTitle => 'Discreet diagnostics log';

  @override
  String get protLog =>
      'It stays on the device and only keeps server names, never full addresses or tokens.';

  @override
  String get yourDataIntro =>
      'Osound has no account, no ads and no statistics. Nothing is sent to On55db or to anyone other than the servers listed below, and only what music needs.';

  @override
  String get storedOnPhone => 'What is stored on your device';

  @override
  String get storedOnPhoneNote =>
      'Everything is in the app\'s private space: other apps can\'t access it, nothing is backed up to the cloud, and it all disappears if you uninstall Osound.';

  @override
  String favoriteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '$count favorite',
    );
    return '$_temp0';
  }

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '$count playlist',
    );
    return '$_temp0';
  }

  @override
  String dataLibraryText(String favorites, String playlists) {
    return '$favorites, $playlists. App private storage.';
  }

  @override
  String get clearLibraryTitle => 'Clear the library?';

  @override
  String get clearLibraryMessage =>
      'Your favorites, playlists and history will be deleted for good.';

  @override
  String get libraryCleared => 'Library cleared';

  @override
  String dataHistoryText(String songs, String max, String detail) {
    return '$songs ($max at most). $detail';
  }

  @override
  String get historyUsedFor =>
      'Used for “Recently played” and recommendations.';

  @override
  String get historyOff => 'Recording off.';

  @override
  String dataAudioCacheText(String used, String limit) {
    return '$used of $limit. Played songs, to replay them without network. Cache folder: the system may empty it if space runs low. The loudness of each played song is kept too (a few bytes, for volume normalization).';
  }

  @override
  String get audioCacheEmptied => 'Audio cache emptied';

  @override
  String get artwork => 'Artwork';

  @override
  String dataArtworkText(String size) {
    return '$size. Song images, kept for 60 days. Cache folder.';
  }

  @override
  String get clearArtworkTitle => 'Empty the artwork cache?';

  @override
  String get clearArtworkMessage =>
      'Images will be downloaded again when they are shown.';

  @override
  String get artworkCleared => 'Artwork cleared';

  @override
  String get streamAddresses => 'Audio stream addresses';

  @override
  String addressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses',
      one: '$count address',
    );
    return '$_temp0';
  }

  @override
  String dataStreamsText(String count) {
    return '$count. To restart a recent song without a new search. They expire on their own after a few hours.';
  }

  @override
  String get clearStreamsTitle => 'Clear the stream addresses?';

  @override
  String get clearStreamsMessage => 'The next songs will be looked up again.';

  @override
  String get streamsCleared => 'Addresses cleared';

  @override
  String get youtubeSession => 'YouTube session';

  @override
  String get sessionPresent => 'Present';

  @override
  String get sessionNone => 'None';

  @override
  String dataSessionText(String state) {
    return '$state. Anonymous visitor ID YouTube gives every app, kept 7 days at most. No account.';
  }

  @override
  String get forgetSessionTitle => 'Forget the YouTube session?';

  @override
  String get forgetSessionMessage =>
      'A new anonymous session will be requested at the next search.';

  @override
  String get sessionForgotten => 'Session forgotten';

  @override
  String get diagnosticsLog => 'Diagnostics log';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '$count line',
    );
    return '$_temp0';
  }

  @override
  String dataLogText(String lines) {
    return '$lines. Song loading steps, to understand a problem (🐞 button). Server names only, no full address. It only leaves the device if you copy it yourself.';
  }

  @override
  String get clearLogTitle => 'Clear the log?';

  @override
  String get clearLogMessage => 'The diagnostics log will be emptied.';

  @override
  String get logCleared => 'Log cleared';

  @override
  String get dataSettingsText =>
      'Your choices in Settings, including the language. App private storage. To reset them: advanced mode, “Reset settings” (the language is kept).';

  @override
  String get downloadedUpdate => 'Downloaded update';

  @override
  String get dataUpdateText =>
      'The file of a new version, while it is installed. Deleted as soon as Android has copied it, and at the next launch at the latest.';

  @override
  String get leavesPhone => 'What leaves the device';

  @override
  String get leavesPhoneNote =>
      'As with any connection, each of these servers sees your IP address. Everything goes over HTTPS.';

  @override
  String get youtubeServers => 'YouTube and YouTube Music';

  @override
  String get dataYoutubeText =>
      'Your searches, the ID of the songs you play (for info, suggestions and sound) and the anonymous session. When the sound doesn\'t go through an Invidious server, it comes straight from YouTube (googlevideo.com), PipePipe included. Never your library or your history.';

  @override
  String get streamServerTitle => 'Audio source';

  @override
  String get dataServerAuto =>
      'Automatic classic mode: the ID of the song you play, sent to a public Invidious instance. The list of instances comes from api.invidious.io (once a day at most).';

  @override
  String dataServerManual(String host) {
    return 'My server mode: the ID of the song you play, sent to $host.';
  }

  @override
  String get yourServer => 'your server';

  @override
  String get dataServerOff => 'Off: no server in between is contacted.';

  @override
  String get imageServers => 'YouTube image servers';

  @override
  String get dataImagesText =>
      'The address of each artwork shown (i.ytimg.com, lh3.googleusercontent.com), only once thanks to the cache.';

  @override
  String get dataGithubManual =>
      'Updates in Manual mode: contacted only when you open the releases page.';

  @override
  String get dataGithubAuto =>
      'One request for the list of Osound versions at startup, then the download if you install an update. No ID sent.';

  @override
  String get neverLeaves => 'What never leaves';

  @override
  String get neverLeavesNote =>
      'Your library, history, settings and diagnostics log stay on the device. No cloud backup, no transfer to a new device, no usage statistics, no crash report sent.';

  @override
  String get clearEverything => 'Clear everything';

  @override
  String get clearEverythingTitle => 'Clear everything?';

  @override
  String get clearEverythingMessage =>
      'Library, history, caches, stream addresses, YouTube session and log will be deleted. Your settings are kept.';

  @override
  String get everythingCleared => 'All data has been cleared';

  @override
  String get sectionSound => 'Sound';

  @override
  String get sectionBattery => 'Battery';

  @override
  String get audioQuality => 'Audio quality';

  @override
  String get qualityAuto => 'Automatic';

  @override
  String get qualityMax => 'Max';

  @override
  String get qualityHigh => 'High';

  @override
  String get qualityMedium => 'Medium';

  @override
  String get qualityLow => 'Low';

  @override
  String get qualityAutoDesc =>
      'Follows the measured connection speed (Low to High)';

  @override
  String get qualityMaxDesc =>
      'Best stream available (Opus 160 kbit/s on Android)';

  @override
  String get qualityHighDesc => 'AAC 128 kbit/s, decoded by the phone\'s chip';

  @override
  String get qualityMediumDesc => 'About 70 kbit/s';

  @override
  String get qualityLowDesc => 'About 50 kbit/s, the smallest download';

  @override
  String get qualityNote =>
      'Songs already saved on the device replay in the quality they were saved in.';

  @override
  String get volumeNormalization => 'Volume normalization';

  @override
  String get volumeNormalizationDesc =>
      'Every song at the same loudness, no jump between a quiet and a loud one';

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerOff => 'Off';

  @override
  String equalizerOnPreset(String preset) {
    return 'On · $preset';
  }

  @override
  String get equalizerUnsupported => 'Android only for now';

  @override
  String get useEqualizer => 'Use the equalizer';

  @override
  String get equalizerPresets => 'Presets';

  @override
  String get equalizerBands => 'Bands';

  @override
  String get equalizerResetFlat => 'Reset to flat';

  @override
  String get equalizerNote =>
      'Applied on the phone by Android\'s audio effects, to Osound only. The bands depend on your phone.';

  @override
  String get equalizerIosNote =>
      'The equalizer works on Android only for now: on iPhone, the system player Osound uses doesn\'t accept audio effects.';

  @override
  String get equalizerRestartNote =>
      'Restart Osound to turn on the audio effects (they were off at launch).';

  @override
  String get eqPresetFlat => 'Flat';

  @override
  String get eqPresetBassBoost => 'Bass boost';

  @override
  String get eqPresetTrebleBoost => 'Treble boost';

  @override
  String get eqPresetVocal => 'Vocals';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetElectronic => 'Electronic';

  @override
  String get eqPresetClassical => 'Classical';

  @override
  String get eqPresetAcoustic => 'Acoustic';

  @override
  String get eqPresetCustom => 'Custom';

  @override
  String get volumeLimiter => 'Volume limiter';

  @override
  String get limiterOff => 'Off';

  @override
  String limiterValue(String db) {
    return 'Max $db dBFS';
  }

  @override
  String get limiterLevel => 'Maximum output level';

  @override
  String get limiterNone => 'No limit';

  @override
  String limiterChoice(String db) {
    return '$db dBFS';
  }

  @override
  String get limiterExplain =>
      'Osound keeps its own digital output at or below this level, the same on every device, pair of headphones or speaker. 0 dBFS is the loudest a digital signal can be; each −6 dB halves it.';

  @override
  String get limiterHonest =>
      'What it can\'t do: an app can\'t measure the real loudness in your ears (dB SPL). That depends on your headphones and the system volume, and needs calibrated hardware (like Pixel Buds or the system \"sound dose\" feature of some phones).';

  @override
  String get hearingProtection => 'Hearing protection (system)';

  @override
  String get soundDoseAndroid =>
      'On phones that support it, Android warns you when listening has been too loud for too long (sound dose) and can lower the volume. Osound\'s playback counts toward it like any music app.';

  @override
  String get soundDoseIos =>
      'On iPhone: Settings → Sounds & Haptics → Headphone Safety, to reduce loud audio and get headphone notifications. Osound\'s playback counts toward it like any music app.';

  @override
  String get openSoundSettings => 'Open sound settings';

  @override
  String get closeBehavior => 'In the background';

  @override
  String get closeIdle => 'Stop after 5 min with nothing playing';

  @override
  String get closeIdleDesc => 'Default. Music keeps playing in the background';

  @override
  String get closeWindow => 'Stop when its window is closed';

  @override
  String get closeWindowDesc =>
      'Swiped away from recent apps: everything stops, music too';

  @override
  String get closeLeave => 'Stop as soon as it leaves the screen';

  @override
  String get closeLeaveDesc =>
      'Home button, other app or screen off: music stops too';

  @override
  String get settingsPresets => 'Settings presets';

  @override
  String get settingsPresetsDesc =>
      'Battery saver, performance, compatibility, your own';

  @override
  String get readyPresets => 'Ready-made presets';

  @override
  String get presetBattery => 'Battery saver';

  @override
  String get presetBatteryDesc =>
      'Medium quality, no equalizer, fewer animations, bigger cache';

  @override
  String get presetPerformance => 'Performance';

  @override
  String get presetPerformanceDesc =>
      'Max quality, biggest cache, app kept ready in the background';

  @override
  String get presetCompatibility => 'Compatibility';

  @override
  String get presetCompatibilityDesc =>
      'AAC 128 kbit/s and no audio effects, for phones where playback has trouble';

  @override
  String get yourPresets => 'Your presets';

  @override
  String customPresetName(int number) {
    return 'Custom #$number';
  }

  @override
  String get presetEmpty => 'Empty';

  @override
  String get presetSaveCurrent => 'Save current settings here';

  @override
  String get presetApply => 'Apply';

  @override
  String get presetRename => 'Rename';

  @override
  String get presetNameTitle => 'Preset name';

  @override
  String get save => 'Save';

  @override
  String presetApplied(String name) {
    return '“$name” applied';
  }

  @override
  String presetSaved(String name) {
    return 'Saved in “$name”';
  }

  @override
  String get presetDeleted => 'Preset deleted';

  @override
  String get presetsExportImport => 'Export and import';

  @override
  String get presetsExport => 'Export to a file';

  @override
  String get presetsImport => 'Import a file';

  @override
  String get presetsShareNote =>
      'Nothing is stored on a server: a file is how to move your presets to a new device or share them with the community. Language, audio source, history and privacy settings are never part of a preset.';

  @override
  String get presetsExported => 'Presets exported';

  @override
  String get presetsNothingToExport => 'Save a preset first';

  @override
  String presetsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presets imported',
      one: '1 preset imported',
    );
    return '$_temp0';
  }

  @override
  String get presetsImportInvalid => 'This file isn\'t an Osound presets file';

  @override
  String get presetsImportTitle => 'Import presets?';

  @override
  String presetsImportMessage(String slots) {
    return 'The file\'s presets replace yours in the same slots: $slots.';
  }

  @override
  String get importAction => 'Import';

  @override
  String get presetsFileError => 'Couldn\'t use the file';

  @override
  String get repeatOff => 'Repeat: off';

  @override
  String get repeatAll => 'Repeat all';

  @override
  String get repeatOne => 'Repeat one';

  @override
  String get backupLibrary => 'Back up the library';

  @override
  String get backupLibraryDesc =>
      'Favorites, playlists, history and settings in one file';

  @override
  String get restoreLibrary => 'Restore a backup';

  @override
  String get restoreLibraryDesc => 'On this device or a new one';

  @override
  String get backupNote =>
      'The file stays with you: no account, no server. Keep it somewhere safe, it holds your listening history.';

  @override
  String get backupSaved => 'Library backed up';

  @override
  String get backupFileError => 'Couldn\'t use the file';

  @override
  String get backupInvalid => 'This file isn\'t an Osound backup';

  @override
  String get restoreTitle => 'Restore this backup?';

  @override
  String get restoreMessage =>
      'Favorites, playlists and history are added to what\'s already here; nothing is deleted. The settings from the file replace yours.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get backupSettings => 'Your settings';

  @override
  String backupFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liked songs',
      one: '1 liked song',
    );
    return '$_temp0';
  }

  @override
  String backupPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String backupHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs in the history',
      one: '1 song in the history',
    );
    return '$_temp0';
  }

  @override
  String restoreFrom(String date) {
    return 'Backup from $date:';
  }

  @override
  String get libraryAdd => 'Add';

  @override
  String get sharePlaylist => 'Share playlist';

  @override
  String get shareAsText => 'Share as text';

  @override
  String get shareAsTextHint =>
      'A list of the songs to paste in any message app; Osound opens it back';

  @override
  String get shareAsFile => 'Share as file';

  @override
  String get shareAsFileHint => 'An Osound playlist file (.osound.json)';

  @override
  String get savePlaylistFile => 'Save as file';

  @override
  String get playlistFileSaved => 'Playlist saved';

  @override
  String get shareFailed => 'Couldn\'t open the share menu';

  @override
  String shareMoreSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…and $count more songs',
      one: '…and 1 more song',
    );
    return '$_temp0';
  }

  @override
  String get shareTextFooter =>
      'To open it in Osound (free, ad-free): Library → + → Import a playlist → Paste, with this whole message.';

  @override
  String get importPlaylist => 'Import a playlist';

  @override
  String get importPlaylistHint =>
      'Shared with you, from another app, or from a link';

  @override
  String get importFromFile => 'Open a file';

  @override
  String get importFromFileHint =>
      'Osound playlist, CSV or JSON export (Spotify, Deezer, Apple Music tools…), M3U, Apple Music text or XML';

  @override
  String get importFromText => 'Paste a link or text';

  @override
  String get importFromTextHint =>
      'Public playlist link (YouTube Music, Deezer, Spotify, Apple Music), a shared Osound playlist, or one song per line';

  @override
  String get importPasteHint => 'Paste here';

  @override
  String get paste => 'Paste';

  @override
  String get importPrivacyNote =>
      'Files and shared Osound playlists are read on this device. A link is read once, from the service in the link, after you confirm. Songs are then found with the search, like in the Search tab. No account, nothing kept anywhere else.';

  @override
  String get importLinkTitle => 'Read this playlist?';

  @override
  String importLinkMessage(String host) {
    return 'Osound will open the public page of this playlist on $host, once, to read its song list. $host sees this request like a visit from a browser, without any account.';
  }

  @override
  String get importLinkNotFound =>
      'This playlist couldn\'t be read. It may be private or deleted; an export file works for any playlist.';

  @override
  String get importNothingFound =>
      'No songs found in it. Supported: Osound playlists, CSV, JSON, M3U, Apple Music text or XML, and lists with one song per line.';

  @override
  String get importedPlaylistName => 'Imported playlist';

  @override
  String importSearchNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count songs will be looked up with the search (one search each).',
      one: '1 song will be looked up with the search.',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total, int found) {
    return '$done / $total · $found found';
  }

  @override
  String get importStop => 'Stop and keep what was found';

  @override
  String get importStopping => 'Stopping…';

  @override
  String importDone(String names) {
    return 'Added to your library: $names';
  }

  @override
  String get importNoneFound => 'No songs could be found';

  @override
  String importResult(int found, int missing) {
    return '$found found · $missing not found';
  }

  @override
  String get importMissingTitle => 'Not found';

  @override
  String get copyList => 'Copy list';

  @override
  String get copied => 'Copied';

  @override
  String get done => 'Done';

  @override
  String get onThisPhone => 'On this device';

  @override
  String get onThisPhoneEmpty => 'Add your own music files';

  @override
  String get localSongsEmpty =>
      'Music files from this device play here, offline, alongside everything else: favorites, playlists, queue. Pick them in the file picker; Osound keeps its own copy, so no storage permission is needed.';

  @override
  String get addLocalSongs => 'Add music files';

  @override
  String get addLocalSongsHint => 'Songs stored on this device, played offline';

  @override
  String addingLocalSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adding $count files…',
      one: 'Adding 1 file…',
    );
    return '$_temp0';
  }

  @override
  String localSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs added',
      one: '1 song added',
    );
    return '$_temp0';
  }

  @override
  String localSongsAlreadyThere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already there',
      one: '1 already there',
    );
    return '$_temp0';
  }

  @override
  String localSongsUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formats not supported',
      one: '1 format not supported',
    );
    return '$_temp0';
  }

  @override
  String localSongsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count couldn\'t be copied',
      one: '1 couldn\'t be copied',
    );
    return '$_temp0';
  }

  @override
  String get removeLocalSong => 'Remove from Osound';

  @override
  String get removeLocalSongTitle => 'Remove this song?';

  @override
  String removeLocalSongMessage(String title) {
    return '\"$title\" will be removed from Osound, its playlists and favorites. The original file on your device stays where it is.';
  }

  @override
  String get errorLocalFileMissing =>
      'This song\'s file is no longer in Osound. Add it again from Library → On this device.';

  @override
  String dataLocalSongsText(String songs, String size) {
    return '$songs from your own music files, copied into Osound ($size). Played offline, never sent anywhere. Deleting removes Osound\'s copies (and these songs from your playlists and favorites), not your original files.';
  }

  @override
  String get clearLocalSongsTitle => 'Delete songs from this device?';

  @override
  String get clearLocalSongsMessage =>
      'Osound\'s copies of your music files are deleted, and those songs leave your playlists and favorites. Your original files are not touched.';

  @override
  String get localSongsCleared => 'Songs from this device deleted';

  @override
  String get infinitePlay => 'Infinite play';

  @override
  String get infinitePlayDesc =>
      'When the queue ends, Osound keeps going with similar songs you haven\'t heard yet. Not used while repeat is on.';

  @override
  String get transitions => 'Transitions';

  @override
  String get transitionsOff => 'Off';

  @override
  String transitionsSummary(int seconds) {
    return 'Crossfade $seconds s';
  }

  @override
  String get transitionsSmoothOnly => 'Gentle fades only';

  @override
  String get crossfade => 'Crossfade between songs';

  @override
  String get crossfadeDesc =>
      'The end of a song blends into the next one. Turned off between songs of the same album, so albums meant to play without gaps stay intact.';

  @override
  String get crossfadeLength => 'Crossfade length';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get smoothControls => 'Gentle fades on play, pause and skip';

  @override
  String get smoothControlsDesc =>
      'The sound fades in and out instead of cutting abruptly.';

  @override
  String get fadeLength => 'Fade length';

  @override
  String millisecondsValue(int ms) {
    return '$ms ms';
  }

  @override
  String get transitionsNote =>
      'The crossfade plays the end of the song from its copy on the device, which Osound downloads in full at the start of each song: no extra network or battery. Unplugging headphones still pauses at once.';

  @override
  String get theme => 'Theme';

  @override
  String get themeStyle => 'Style';

  @override
  String get themeClassic => 'Classic';

  @override
  String get themeClassicDesc =>
      'Osound\'s dark theme. Black saves battery on OLED screens.';

  @override
  String get themeColors => 'Colors';

  @override
  String get themeColorsDesc =>
      'Your accent and background colors, dark or light.';

  @override
  String get themeArtwork => 'Follows the song';

  @override
  String get themeArtworkDesc =>
      'The accent color comes from the playing song\'s artwork.';

  @override
  String get themeImage => 'Picture';

  @override
  String get themeImageDesc =>
      'A background picture; the app\'s colors are taken from it.';

  @override
  String get themeAccent => 'Accent color';

  @override
  String get themeOtherColor => 'Any other color';

  @override
  String get themeBackground => 'Background';

  @override
  String get themeContrastNote =>
      'Colors are checked for contrast: an accent too close to the background is made lighter or darker so text and buttons stay readable.';

  @override
  String get themePicture => 'Picture';

  @override
  String get themeBlur => 'Blur the picture';

  @override
  String get themeBlurDesc => 'Lists are easier to read on a blurred picture.';

  @override
  String get themePictureNote =>
      'The picture is veiled so text always reads well, and drawn only once: themes cost no extra battery. Your photo is copied into Osound\'s storage on this device and never leaves it.';

  @override
  String get themePhotoError => 'This picture can\'t be used';

  @override
  String get pictureSakura => 'Cherry blossoms';

  @override
  String get pictureStars => 'Starry night';

  @override
  String get pictureAurora => 'Northern lights';

  @override
  String get pictureSunset => 'Sunset';

  @override
  String get pictureOcean => 'Ocean';

  @override
  String get pictureMountains => 'Misty mountains';

  @override
  String get pictureYourPhoto => 'Your photo';

  @override
  String tooManySkips(int seconds) {
    return 'Too many quick skips: please let this song play at least $seconds s';
  }

  @override
  String get closeIdleDescDesktop =>
      'Default. Closing the window while music plays keeps it playing (the window is minimized); with nothing playing, Osound quits';

  @override
  String get closeWindowDescDesktop =>
      'Closing the window quits Osound, music too';

  @override
  String get closeLeaveDescDesktop =>
      'Minimizing or closing the window: music stops too';

  @override
  String get updatesNoteDesktop =>
      'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. On a computer, “Download” opens the release page: take the file for your system and install it over the current version. Your favorites, playlists and settings are kept.';

  @override
  String get updateDesktopKeepsData =>
      'Install the new version over this one: your favorites, playlists and settings are kept.';

  @override
  String get downloadUpdate => 'Download';

  @override
  String get protUpdatesDesktop =>
      'Only looked for in the official repository, over HTTPS. On a computer, Osound never installs anything by itself: you download the new version from its release page.';

  @override
  String get protBackupDesktop =>
      'Osound\'s data stays in its own folder on this computer and is never sent to a cloud. To move your library, use the backup file in Settings.';

  @override
  String get equalizerDesktopNote =>
      'The equalizer works on Android only for now: on computers, Osound\'s player doesn\'t apply audio effects yet.';

  @override
  String get soundDoseDesktop =>
      'On a computer, use the limiter above and keep the system volume reasonable: most systems don\'t measure how loud your headphones are.';

  @override
  String get copyAsText => 'Copy as text';

  @override
  String get shareTextCopied => 'Copied: paste it in any app or message';

  @override
  String get sourcePipePipeTitle => 'PipePipe';

  @override
  String get sourcePipePipeDesc =>
      'Recommended. PipePipe extractors first; public Invidious instances only after 2 failed attempts';

  @override
  String get sourcePipePipeLabel => 'PipePipe · recommended';

  @override
  String get sourcePipePipeInfo => 'PipePipe first, then Invidious';

  @override
  String get sourcePipePipeInfoDesc =>
      'PipePipe finds the sound on this device. If it fails twice for a song, a public Invidious instance takes over.';

  @override
  String get sourcePipePipeNotHere =>
      'PipePipe only works on Android for now: on this device, the public Invidious instances are used.';

  @override
  String get dataServerPipePipe =>
      'PipePipe mode: the ID of the song you play, sent to YouTube by PipePipe, on this device. After 2 failed attempts, it is sent to a public Invidious instance instead.';
}
