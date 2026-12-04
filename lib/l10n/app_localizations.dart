// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @actionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionView;

  /// No description provided for @actionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get actionDetails;

  /// No description provided for @actionRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get actionRenew;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @languageScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageScreenTitle;

  /// No description provided for @languageScreenNote.
  ///
  /// In en, this message translates to:
  /// **'You can change it later in Settings.'**
  String get languageScreenNote;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @startupFailed.
  ///
  /// In en, this message translates to:
  /// **'Osound couldn\'t start.\nClose the app and open it again.'**
  String get startupFailed;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Audio playback'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Osound playback controls'**
  String get notificationChannelDescription;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @updatedTo.
  ///
  /// In en, this message translates to:
  /// **'Osound was updated to version {version}'**
  String updatedTo(String version);

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Osound {version} is available'**
  String updateAvailable(String version);

  /// No description provided for @signatureExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s signature expires {delay}: renew it in SideStore.'**
  String signatureExpiresIn(String delay);

  /// No description provided for @signatureExpired.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s signature has expired: renew it in SideStore.'**
  String get signatureExpired;

  /// No description provided for @delayExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get delayExpired;

  /// No description provided for @delayHours.
  ///
  /// In en, this message translates to:
  /// **'in {hours} h'**
  String delayHours(String hours);

  /// No description provided for @delayDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{in {days} day} other{in {days} days}}'**
  String delayDays(int days);

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @greetingDay.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greetingDay;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @recentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get recentlyPlayed;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Search for something to get started: what you play will show up here.'**
  String get homeEmpty;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Songs, artists…'**
  String get searchHint;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search for a song or an artist'**
  String get searchPrompt;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @newPlaylist.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get newPlaylist;

  /// No description provided for @likedSongs.
  ///
  /// In en, this message translates to:
  /// **'Liked songs'**
  String get likedSongs;

  /// No description provided for @songCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} song} other{{count} songs}}'**
  String songCount(int count);

  /// No description provided for @playlist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get playlist;

  /// No description provided for @deletePlaylistTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the playlist?'**
  String get deletePlaylistTitle;

  /// No description provided for @deletePlaylistMessage.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be deleted from this device.'**
  String deletePlaylistMessage(String name);

  /// No description provided for @noSongsYet.
  ///
  /// In en, this message translates to:
  /// **'No songs yet'**
  String get noSongsYet;

  /// No description provided for @playAll.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get playAll;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @playlistNotFound.
  ///
  /// In en, this message translates to:
  /// **'Playlist not found'**
  String get playlistNotFound;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @playNext.
  ///
  /// In en, this message translates to:
  /// **'Play next'**
  String get playNext;

  /// No description provided for @playingNext.
  ///
  /// In en, this message translates to:
  /// **'Playing next: {title}'**
  String playingNext(String title);

  /// No description provided for @addToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get addToQueue;

  /// No description provided for @addedToQueue.
  ///
  /// In en, this message translates to:
  /// **'Added to queue'**
  String get addedToQueue;

  /// No description provided for @addToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to a playlist'**
  String get addToPlaylist;

  /// No description provided for @removeFromThisPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Remove from this playlist'**
  String get removeFromThisPlaylist;

  /// No description provided for @addedToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Added to the playlist'**
  String get addedToPlaylist;

  /// No description provided for @playlistNameHint.
  ///
  /// In en, this message translates to:
  /// **'Playlist name'**
  String get playlistNameHint;

  /// No description provided for @nothingPlaying.
  ///
  /// In en, this message translates to:
  /// **'Nothing playing'**
  String get nothingPlaying;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'NOW PLAYING'**
  String get nowPlaying;

  /// No description provided for @queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queue;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get queueEmpty;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @playbackDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Playback diagnostics'**
  String get playbackDiagnostics;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @diagnosticsCopied.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied'**
  String get diagnosticsCopied;

  /// No description provided for @diagnosticsNote.
  ///
  /// In en, this message translates to:
  /// **'Stays on your device: nothing is saved or sent. Copy it to report a problem. The log lines are in French, the developer\'s language.'**
  String get diagnosticsNote;

  /// No description provided for @diagnosticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Play a song.'**
  String get diagnosticsEmpty;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @playbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Playback failed. Tap for details.'**
  String get playbackFailed;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t connect. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The music service isn\'t responding properly. Try again later.'**
  String get errorServer;

  /// No description provided for @errorServerCode.
  ///
  /// In en, this message translates to:
  /// **'The music service isn\'t responding properly ({code}). Try again later.'**
  String errorServerCode(String code);

  /// No description provided for @errorParse.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from the service. An app update may be needed.'**
  String get errorParse;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This song can\'t be played ({detail}).'**
  String errorUnavailable(String detail);

  /// Every playback server (PipePipe, public Invidious instances and YouTube directly) is blocked or down at the moment.
  ///
  /// In en, this message translates to:
  /// **'No playback server is answering right now: YouTube is blocking the public servers. Try again in a few minutes, or set your own Invidious server in Settings (Audio source).'**
  String get errorNoServer;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnexpected;

  /// No description provided for @playerError.
  ///
  /// In en, this message translates to:
  /// **'“{title}”: {message}'**
  String playerError(String title, String message);

  /// No description provided for @installCancelled.
  ///
  /// In en, this message translates to:
  /// **'Installation cancelled.'**
  String get installCancelled;

  /// No description provided for @installConflict.
  ///
  /// In en, this message translates to:
  /// **'Android refused the update: the installed version isn\'t signed with the official key. Install this version manually from GitHub (one last uninstall will be needed).'**
  String get installConflict;

  /// No description provided for @installStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space.'**
  String get installStorage;

  /// No description provided for @installFailed.
  ///
  /// In en, this message translates to:
  /// **'Installation failed.'**
  String get installFailed;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed ({detail})'**
  String downloadFailed(String detail);

  /// No description provided for @unexpectedErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: {detail}'**
  String unexpectedErrorDetail(String detail);

  /// No description provided for @installedVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version: {version}'**
  String installedVersion(String version);

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @noReleaseNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes for this version.'**
  String get noReleaseNotes;

  /// No description provided for @updateKeepsData.
  ///
  /// In en, this message translates to:
  /// **'Your favorites, playlists, history and settings are kept.'**
  String get updateKeepsData;

  /// No description provided for @updateSideStoreKeepsData.
  ///
  /// In en, this message translates to:
  /// **'SideStore will open and install the new version over the current app. Your favorites, playlists, history and settings are kept.'**
  String get updateSideStoreKeepsData;

  /// No description provided for @downloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent} %'**
  String downloadingPercent(String percent);

  /// No description provided for @verifyingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Checking the file and its signature…'**
  String get verifyingUpdate;

  /// No description provided for @installingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Android will ask you to confirm the update. The app will close during the installation: open it again afterwards.'**
  String get installingUpdate;

  /// No description provided for @needsInstallPermission.
  ///
  /// In en, this message translates to:
  /// **'To install the update, allow Osound to install apps (“Unknown sources”), then come back here and tap “Install”.'**
  String get needsInstallPermission;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @skipThisVersion.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get skipThisVersion;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @viewOnGitHub.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get viewOnGitHub;

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @updateErrorVersion.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the app\'s version'**
  String get updateErrorVersion;

  /// No description provided for @updateErrorNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file for this device in this version'**
  String get updateErrorNoFile;

  /// No description provided for @updateErrorDownload.
  ///
  /// In en, this message translates to:
  /// **'Download interrupted ({detail})'**
  String updateErrorDownload(String detail);

  /// No description provided for @updateErrorInstall.
  ///
  /// In en, this message translates to:
  /// **'Can\'t install ({detail})'**
  String updateErrorInstall(String detail);

  /// No description provided for @verifyMissing.
  ///
  /// In en, this message translates to:
  /// **'Downloaded file not found'**
  String get verifyMissing;

  /// No description provided for @verifyCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is corrupted (different SHA-256 fingerprint)'**
  String get verifyCorrupt;

  /// No description provided for @verifyNotAnApp.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a valid Android app'**
  String get verifyNotAnApp;

  /// No description provided for @verifyNotOsound.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t Osound ({name})'**
  String verifyNotOsound(String name);

  /// No description provided for @verifyWrongVersion.
  ///
  /// In en, this message translates to:
  /// **'Unexpected version in the file ({version})'**
  String verifyWrongVersion(String version);

  /// No description provided for @verifyUnreadableSignature.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read the app\'s signature'**
  String get verifyUnreadableSignature;

  /// No description provided for @verifySignatureMismatch.
  ///
  /// In en, this message translates to:
  /// **'Signature differs from the installed app: update refused'**
  String get verifySignatureMismatch;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesTitle;

  /// No description provided for @channelAllShort.
  ///
  /// In en, this message translates to:
  /// **'All versions'**
  String get channelAllShort;

  /// No description provided for @channelMinorShort.
  ///
  /// In en, this message translates to:
  /// **'New features only'**
  String get channelMinorShort;

  /// No description provided for @channelMajorShort.
  ///
  /// In en, this message translates to:
  /// **'Major versions only'**
  String get channelMajorShort;

  /// No description provided for @channelManualShort.
  ///
  /// In en, this message translates to:
  /// **'Manual (no automatic check)'**
  String get channelManualShort;

  /// No description provided for @channelAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get channelAll;

  /// No description provided for @channelMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get channelMinor;

  /// No description provided for @channelMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get channelMajor;

  /// No description provided for @channelManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get channelManual;

  /// No description provided for @channelAllDesc.
  ///
  /// In en, this message translates to:
  /// **'Every new version, small fixes included (default)'**
  String get channelAllDesc;

  /// No description provided for @channelMinorDesc.
  ///
  /// In en, this message translates to:
  /// **'New features (0.6.0, 1.0.0…), without the small fixes (0.6.1)'**
  String get channelMinorDesc;

  /// No description provided for @channelMajorDesc.
  ///
  /// In en, this message translates to:
  /// **'Only major versions (1.0.0, 2.0.0…)'**
  String get channelMajorDesc;

  /// No description provided for @channelManualDesc.
  ///
  /// In en, this message translates to:
  /// **'No automatic check: the button opens the releases page on GitHub'**
  String get channelManualDesc;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Osound is up to date'**
  String get upToDate;

  /// No description provided for @checkFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t check right now'**
  String get checkFailed;

  /// No description provided for @skippedForgotten.
  ///
  /// In en, this message translates to:
  /// **'This version will be offered again'**
  String get skippedForgotten;

  /// No description provided for @updatesNoteIos.
  ///
  /// In en, this message translates to:
  /// **'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. On iPhone, “Update” hands the new version to SideStore, which installs it over the current app and keeps your data.'**
  String get updatesNoteIos;

  /// No description provided for @updatesNoteAndroid.
  ///
  /// In en, this message translates to:
  /// **'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. Before installing, the file is checked: SHA-256 fingerprint, package name, version and the same signing key as the installed app. Your favorites, playlists and settings are kept.'**
  String get updatesNoteAndroid;

  /// No description provided for @openReleasesOnGitHub.
  ///
  /// In en, this message translates to:
  /// **'Open the releases on GitHub'**
  String get openReleasesOnGitHub;

  /// No description provided for @checkForUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdate;

  /// No description provided for @signatureValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Signature valid until {date} ({delay})'**
  String signatureValidUntil(String date, String delay);

  /// No description provided for @signatureRenewHint.
  ///
  /// In en, this message translates to:
  /// **'SideStore renews it on its own before it ends (LocalDevVPN connected). Tap to open SideStore and renew it.'**
  String get signatureRenewHint;

  /// No description provided for @addSideStoreSource.
  ///
  /// In en, this message translates to:
  /// **'Add the Osound source to SideStore'**
  String get addSideStoreSource;

  /// No description provided for @addSideStoreSourceDesc.
  ///
  /// In en, this message translates to:
  /// **'SideStore will show Osound and its updates, and renews the app\'s signature every 7 days.'**
  String get addSideStoreSourceDesc;

  /// No description provided for @unskipVersion.
  ///
  /// In en, this message translates to:
  /// **'Stop skipping the skipped version'**
  String get unskipVersion;

  /// No description provided for @unskipVersionDesc.
  ///
  /// In en, this message translates to:
  /// **'Version {version}: it will be offered again'**
  String unskipVersionDesc(String version);

  /// No description provided for @audioSource.
  ///
  /// In en, this message translates to:
  /// **'Audio source'**
  String get audioSource;

  /// No description provided for @sourceAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic classic'**
  String get sourceAutoLabel;

  /// No description provided for @sourceManualUnset.
  ///
  /// In en, this message translates to:
  /// **'My server (not chosen yet)'**
  String get sourceManualUnset;

  /// No description provided for @sourceManualHost.
  ///
  /// In en, this message translates to:
  /// **'My server: {host}'**
  String sourceManualHost(String host);

  /// No description provided for @sourceOffLabel.
  ///
  /// In en, this message translates to:
  /// **'YouTube directly'**
  String get sourceOffLabel;

  /// No description provided for @serverAddressRefused.
  ///
  /// In en, this message translates to:
  /// **'Address refused. It must start with https:// (http:// only for a server on your local network), with no username or password. Example: https://invidious.example.org'**
  String get serverAddressRefused;

  /// No description provided for @serverSaved.
  ///
  /// In en, this message translates to:
  /// **'Server saved: {name}'**
  String serverSaved(String name);

  /// No description provided for @serverNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Server not recognized: {detail}'**
  String serverNotRecognized(String detail);

  /// No description provided for @instancesFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t get the list right now'**
  String get instancesFetchFailed;

  /// No description provided for @instancesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} instance available} other{{count} instances available}}'**
  String instancesAvailable(int count);

  /// No description provided for @audioSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Search and artwork come from YouTube Music. The sound is found by PipePipe on Android, or goes through an Invidious server, a free project that handles YouTube\'s protections on its side. Audio quality is the same either way.'**
  String get audioSourceNote;

  /// No description provided for @sourceAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic classic'**
  String get sourceAutoTitle;

  /// No description provided for @sourceAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Secondary. Public Invidious instances, picked from their official list'**
  String get sourceAutoDesc;

  /// No description provided for @sourceManualTitle.
  ///
  /// In en, this message translates to:
  /// **'My server'**
  String get sourceManualTitle;

  /// No description provided for @sourceManualDesc.
  ///
  /// In en, this message translates to:
  /// **'An Invidious instance you choose (your own, for example)'**
  String get sourceManualDesc;

  /// No description provided for @sourceOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sourceOffTitle;

  /// No description provided for @sourceOffDesc.
  ///
  /// In en, this message translates to:
  /// **'YouTube directly, no server in between'**
  String get sourceOffDesc;

  /// No description provided for @instancesNotFetched.
  ///
  /// In en, this message translates to:
  /// **'List not fetched yet'**
  String get instancesNotFetched;

  /// No description provided for @instancesKnown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} known instance} other{{count} known instances}}'**
  String instancesKnown(int count);

  /// No description provided for @instancesAutoUpdated.
  ///
  /// In en, this message translates to:
  /// **'The list is updated automatically every day'**
  String get instancesAutoUpdated;

  /// No description provided for @lastInstance.
  ///
  /// In en, this message translates to:
  /// **'Last instance used: {host}'**
  String lastInstance(String host);

  /// No description provided for @refreshList.
  ///
  /// In en, this message translates to:
  /// **'Refresh the list'**
  String get refreshList;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'https://invidious.example.org'**
  String get serverAddressHint;

  /// No description provided for @serverAddressHelper.
  ///
  /// In en, this message translates to:
  /// **'The address of your Invidious instance'**
  String get serverAddressHelper;

  /// No description provided for @testAndSave.
  ///
  /// In en, this message translates to:
  /// **'Test and save'**
  String get testAndSave;

  /// No description provided for @audioSourcePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy: the chosen server sees which songs you play and your IP address, like YouTube. Osound sends it nothing else.'**
  String get audioSourcePrivacy;

  /// No description provided for @decimalSeparator.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalSeparator;

  /// No description provided for @sizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{value} B'**
  String sizeBytes(String value);

  /// No description provided for @sizeKB.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String sizeKB(String value);

  /// No description provided for @sizeMB.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String sizeMB(String value);

  /// No description provided for @sizeGB.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String sizeGB(String value);

  /// No description provided for @historySize.
  ///
  /// In en, this message translates to:
  /// **'History size'**
  String get historySize;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'The list of recently played songs will be deleted.'**
  String get clearHistoryMessage;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @clearAudioCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty the audio cache?'**
  String get clearAudioCacheTitle;

  /// No description provided for @clearAudioCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Songs already downloaded will be downloaded again next time you play them (the current song is kept).'**
  String get clearAudioCacheMessage;

  /// No description provided for @emptyAction.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyAction;

  /// No description provided for @bytesFreed.
  ///
  /// In en, this message translates to:
  /// **'{size} freed'**
  String bytesFreed(String size);

  /// No description provided for @maxAudioCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Maximum audio cache size'**
  String get maxAudioCacheSize;

  /// No description provided for @cacheLimitChoice.
  ///
  /// In en, this message translates to:
  /// **'{size} (about {count} songs)'**
  String cacheLimitChoice(String size, String count);

  /// No description provided for @resetSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset settings?'**
  String get resetSettingsTitle;

  /// No description provided for @resetSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'All settings go back to their default value. Your library, history, cache and language are kept.'**
  String get resetSettingsMessage;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// No description provided for @settingsWereReset.
  ///
  /// In en, this message translates to:
  /// **'Settings reset'**
  String get settingsWereReset;

  /// No description provided for @sectionPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get sectionPlayback;

  /// No description provided for @prefetchNext.
  ///
  /// In en, this message translates to:
  /// **'Preload the next song'**
  String get prefetchNext;

  /// No description provided for @prefetchNextDesc.
  ///
  /// In en, this message translates to:
  /// **'The start of the next song is downloaded along with the current one: it starts without waiting, without waking the radio once more.'**
  String get prefetchNextDesc;

  /// No description provided for @listeningHistory.
  ///
  /// In en, this message translates to:
  /// **'Listening history'**
  String get listeningHistory;

  /// No description provided for @listeningHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps played songs for “Recently played” and recommendations. It stays on your device.'**
  String get listeningHistoryDesc;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @sectionStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get sectionStorage;

  /// No description provided for @audioCache.
  ///
  /// In en, this message translates to:
  /// **'Audio cache'**
  String get audioCache;

  /// No description provided for @audioCacheUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} used of {limit}. Songs played to the end replay without network.'**
  String audioCacheUsage(String used, String limit);

  /// No description provided for @maxCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Maximum cache size'**
  String get maxCacheSize;

  /// No description provided for @maxCacheSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'{size}. Bigger = more songs replayed without network (less battery and data).'**
  String maxCacheSizeDesc(String size);

  /// No description provided for @sectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get sectionPrivacy;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @yourDataDesc.
  ///
  /// In en, this message translates to:
  /// **'What Osound stores, where, and what leaves (or not)'**
  String get yourDataDesc;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @securityDescOn.
  ///
  /// In en, this message translates to:
  /// **'Private screen on, protections active'**
  String get securityDescOn;

  /// No description provided for @securityDescOff.
  ///
  /// In en, this message translates to:
  /// **'Private screen, YouTube session, protections active'**
  String get securityDescOff;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @reduceAnimations.
  ///
  /// In en, this message translates to:
  /// **'Reduce animations'**
  String get reduceAnimations;

  /// No description provided for @reduceAnimationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Screens change without animation. The phone\'s “Remove animations” setting does the same.'**
  String get reduceAnimationsDesc;

  /// No description provided for @advancedMode.
  ///
  /// In en, this message translates to:
  /// **'Advanced mode'**
  String get advancedMode;

  /// No description provided for @advancedModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows every setting, for full control'**
  String get advancedModeDesc;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Default values, without touching your library'**
  String get resetSettingsDesc;

  /// No description provided for @privateScreen.
  ///
  /// In en, this message translates to:
  /// **'Private screen'**
  String get privateScreen;

  /// No description provided for @privateScreenDescIos.
  ///
  /// In en, this message translates to:
  /// **'Hides Osound\'s content in the app switcher. iOS doesn\'t allow blocking screenshots. Doesn\'t change playback.'**
  String get privateScreenDescIos;

  /// No description provided for @privateScreenDescAndroid.
  ///
  /// In en, this message translates to:
  /// **'Hides Osound in recent apps and blocks screenshots. Doesn\'t change playback.'**
  String get privateScreenDescAndroid;

  /// No description provided for @rememberSession.
  ///
  /// In en, this message translates to:
  /// **'Remember the YouTube session'**
  String get rememberSession;

  /// No description provided for @rememberSessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps the anonymous visitor ID YouTube gives every app (7 days max). Off: it is deleted and a new one is requested at each launch (first search a bit slower).'**
  String get rememberSessionDesc;

  /// No description provided for @alwaysOnProtections.
  ///
  /// In en, this message translates to:
  /// **'Protections always on'**
  String get alwaysOnProtections;

  /// No description provided for @protEncryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted connections'**
  String get protEncryptedTitle;

  /// No description provided for @protEncrypted.
  ///
  /// In en, this message translates to:
  /// **'All Internet traffic goes over HTTPS. Unencrypted HTTP is only accepted for a server on your local network.'**
  String get protEncrypted;

  /// No description provided for @protUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified updates'**
  String get protUpdatesTitle;

  /// No description provided for @protUpdatesIos.
  ///
  /// In en, this message translates to:
  /// **'Offered only from the official repository, and installed by SideStore with your confirmation.'**
  String get protUpdatesIos;

  /// No description provided for @protUpdatesAndroid.
  ///
  /// In en, this message translates to:
  /// **'Only from the official repository, with a check of the SHA-256 fingerprint and the signing key. Android always asks for your confirmation.'**
  String get protUpdatesAndroid;

  /// No description provided for @protBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'No cloud backup'**
  String get protBackupTitle;

  /// No description provided for @protBackupIos.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s data is excluded from iCloud and computer backups.'**
  String get protBackupIos;

  /// No description provided for @protBackupAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android neither backs up Osound\'s data to the cloud nor copies it to a new phone.'**
  String get protBackupAndroid;

  /// No description provided for @protTrackersTitle.
  ///
  /// In en, this message translates to:
  /// **'No trackers'**
  String get protTrackersTitle;

  /// No description provided for @protTrackers.
  ///
  /// In en, this message translates to:
  /// **'No advertising ID, no statistics, no account. Permissions kept to the bare minimum.'**
  String get protTrackers;

  /// No description provided for @protSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked settings'**
  String get protSettingsTitle;

  /// No description provided for @protSettings.
  ///
  /// In en, this message translates to:
  /// **'An unknown or damaged value is replaced with its default. A server address is checked (no username or password in it).'**
  String get protSettings;

  /// No description provided for @protLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Discreet diagnostics log'**
  String get protLogTitle;

  /// No description provided for @protLog.
  ///
  /// In en, this message translates to:
  /// **'It stays on the device and only keeps server names, never full addresses or tokens.'**
  String get protLog;

  /// No description provided for @yourDataIntro.
  ///
  /// In en, this message translates to:
  /// **'Osound has no account, no ads and no statistics. Nothing is sent to On55db or to anyone other than the servers listed below, and only what music needs.'**
  String get yourDataIntro;

  /// No description provided for @storedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'What is stored on your device'**
  String get storedOnPhone;

  /// No description provided for @storedOnPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'Everything is in the app\'s private space: other apps can\'t access it, nothing is backed up to the cloud, and it all disappears if you uninstall Osound.'**
  String get storedOnPhoneNote;

  /// No description provided for @favoriteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} favorite} other{{count} favorites}}'**
  String favoriteCount(int count);

  /// No description provided for @playlistCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} playlist} other{{count} playlists}}'**
  String playlistCount(int count);

  /// No description provided for @dataLibraryText.
  ///
  /// In en, this message translates to:
  /// **'{favorites}, {playlists}. App private storage.'**
  String dataLibraryText(String favorites, String playlists);

  /// No description provided for @clearLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the library?'**
  String get clearLibraryTitle;

  /// No description provided for @clearLibraryMessage.
  ///
  /// In en, this message translates to:
  /// **'Your favorites, playlists and history will be deleted for good.'**
  String get clearLibraryMessage;

  /// No description provided for @libraryCleared.
  ///
  /// In en, this message translates to:
  /// **'Library cleared'**
  String get libraryCleared;

  /// No description provided for @dataHistoryText.
  ///
  /// In en, this message translates to:
  /// **'{songs} ({max} at most). {detail}'**
  String dataHistoryText(String songs, String max, String detail);

  /// No description provided for @historyUsedFor.
  ///
  /// In en, this message translates to:
  /// **'Used for “Recently played” and recommendations.'**
  String get historyUsedFor;

  /// No description provided for @historyOff.
  ///
  /// In en, this message translates to:
  /// **'Recording off.'**
  String get historyOff;

  /// No description provided for @dataAudioCacheText.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}. Played songs, to replay them without network. Cache folder: the system may empty it if space runs low. The loudness of each played song is kept too (a few bytes, for volume normalization).'**
  String dataAudioCacheText(String used, String limit);

  /// No description provided for @audioCacheEmptied.
  ///
  /// In en, this message translates to:
  /// **'Audio cache emptied'**
  String get audioCacheEmptied;

  /// No description provided for @artwork.
  ///
  /// In en, this message translates to:
  /// **'Artwork'**
  String get artwork;

  /// No description provided for @dataArtworkText.
  ///
  /// In en, this message translates to:
  /// **'{size}. Song images, kept for 60 days. Cache folder.'**
  String dataArtworkText(String size);

  /// No description provided for @clearArtworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty the artwork cache?'**
  String get clearArtworkTitle;

  /// No description provided for @clearArtworkMessage.
  ///
  /// In en, this message translates to:
  /// **'Images will be downloaded again when they are shown.'**
  String get clearArtworkMessage;

  /// No description provided for @artworkCleared.
  ///
  /// In en, this message translates to:
  /// **'Artwork cleared'**
  String get artworkCleared;

  /// No description provided for @streamAddresses.
  ///
  /// In en, this message translates to:
  /// **'Audio stream addresses'**
  String get streamAddresses;

  /// No description provided for @addressCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} address} other{{count} addresses}}'**
  String addressCount(int count);

  /// No description provided for @dataStreamsText.
  ///
  /// In en, this message translates to:
  /// **'{count}. To restart a recent song without a new search. They expire on their own after a few hours.'**
  String dataStreamsText(String count);

  /// No description provided for @clearStreamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the stream addresses?'**
  String get clearStreamsTitle;

  /// No description provided for @clearStreamsMessage.
  ///
  /// In en, this message translates to:
  /// **'The next songs will be looked up again.'**
  String get clearStreamsMessage;

  /// No description provided for @streamsCleared.
  ///
  /// In en, this message translates to:
  /// **'Addresses cleared'**
  String get streamsCleared;

  /// No description provided for @youtubeSession.
  ///
  /// In en, this message translates to:
  /// **'YouTube session'**
  String get youtubeSession;

  /// No description provided for @sessionPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get sessionPresent;

  /// No description provided for @sessionNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sessionNone;

  /// No description provided for @dataSessionText.
  ///
  /// In en, this message translates to:
  /// **'{state}. Anonymous visitor ID YouTube gives every app, kept 7 days at most. No account.'**
  String dataSessionText(String state);

  /// No description provided for @forgetSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget the YouTube session?'**
  String get forgetSessionTitle;

  /// No description provided for @forgetSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'A new anonymous session will be requested at the next search.'**
  String get forgetSessionMessage;

  /// No description provided for @sessionForgotten.
  ///
  /// In en, this message translates to:
  /// **'Session forgotten'**
  String get sessionForgotten;

  /// No description provided for @diagnosticsLog.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics log'**
  String get diagnosticsLog;

  /// No description provided for @lineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} line} other{{count} lines}}'**
  String lineCount(int count);

  /// No description provided for @dataLogText.
  ///
  /// In en, this message translates to:
  /// **'{lines}. Song loading steps, to understand a problem (🐞 button). Server names only, no full address. It only leaves the device if you copy it yourself.'**
  String dataLogText(String lines);

  /// No description provided for @clearLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the log?'**
  String get clearLogTitle;

  /// No description provided for @clearLogMessage.
  ///
  /// In en, this message translates to:
  /// **'The diagnostics log will be emptied.'**
  String get clearLogMessage;

  /// No description provided for @logCleared.
  ///
  /// In en, this message translates to:
  /// **'Log cleared'**
  String get logCleared;

  /// No description provided for @dataSettingsText.
  ///
  /// In en, this message translates to:
  /// **'Your choices in Settings, including the language. App private storage. To reset them: advanced mode, “Reset settings” (the language is kept).'**
  String get dataSettingsText;

  /// No description provided for @downloadedUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloaded update'**
  String get downloadedUpdate;

  /// No description provided for @dataUpdateText.
  ///
  /// In en, this message translates to:
  /// **'The file of a new version, while it is installed. Deleted as soon as Android has copied it, and at the next launch at the latest.'**
  String get dataUpdateText;

  /// No description provided for @leavesPhone.
  ///
  /// In en, this message translates to:
  /// **'What leaves the device'**
  String get leavesPhone;

  /// No description provided for @leavesPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'As with any connection, each of these servers sees your IP address. Everything goes over HTTPS.'**
  String get leavesPhoneNote;

  /// No description provided for @youtubeServers.
  ///
  /// In en, this message translates to:
  /// **'YouTube and YouTube Music'**
  String get youtubeServers;

  /// No description provided for @dataYoutubeText.
  ///
  /// In en, this message translates to:
  /// **'Your searches, the ID of the songs you play (for info, suggestions and sound) and the anonymous session. When the sound doesn\'t go through an Invidious server, it comes straight from YouTube (googlevideo.com), PipePipe included. Never your library or your history.'**
  String get dataYoutubeText;

  /// No description provided for @streamServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio source'**
  String get streamServerTitle;

  /// No description provided for @dataServerAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic classic mode: the ID of the song you play, sent to a public Invidious instance. The list of instances comes from api.invidious.io (once a day at most).'**
  String get dataServerAuto;

  /// No description provided for @dataServerManual.
  ///
  /// In en, this message translates to:
  /// **'My server mode: the ID of the song you play, sent to {host}.'**
  String dataServerManual(String host);

  /// No description provided for @yourServer.
  ///
  /// In en, this message translates to:
  /// **'your server'**
  String get yourServer;

  /// No description provided for @dataServerOff.
  ///
  /// In en, this message translates to:
  /// **'Off: no server in between is contacted.'**
  String get dataServerOff;

  /// No description provided for @imageServers.
  ///
  /// In en, this message translates to:
  /// **'YouTube image servers'**
  String get imageServers;

  /// No description provided for @dataImagesText.
  ///
  /// In en, this message translates to:
  /// **'The address of each artwork shown (i.ytimg.com, lh3.googleusercontent.com), only once thanks to the cache.'**
  String get dataImagesText;

  /// No description provided for @dataGithubManual.
  ///
  /// In en, this message translates to:
  /// **'Updates in Manual mode: contacted only when you open the releases page.'**
  String get dataGithubManual;

  /// No description provided for @dataGithubAuto.
  ///
  /// In en, this message translates to:
  /// **'One request for the list of Osound versions at startup, then the download if you install an update. No ID sent.'**
  String get dataGithubAuto;

  /// No description provided for @neverLeaves.
  ///
  /// In en, this message translates to:
  /// **'What never leaves'**
  String get neverLeaves;

  /// No description provided for @neverLeavesNote.
  ///
  /// In en, this message translates to:
  /// **'Your library, history, settings and diagnostics log stay on the device. No cloud backup, no transfer to a new device, no usage statistics, no crash report sent.'**
  String get neverLeavesNote;

  /// No description provided for @clearEverything.
  ///
  /// In en, this message translates to:
  /// **'Clear everything'**
  String get clearEverything;

  /// No description provided for @clearEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear everything?'**
  String get clearEverythingTitle;

  /// No description provided for @clearEverythingMessage.
  ///
  /// In en, this message translates to:
  /// **'Library, history, caches, stream addresses, YouTube session and log will be deleted. Your settings are kept.'**
  String get clearEverythingMessage;

  /// No description provided for @everythingCleared.
  ///
  /// In en, this message translates to:
  /// **'All data has been cleared'**
  String get everythingCleared;

  /// No description provided for @sectionSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sectionSound;

  /// No description provided for @sectionBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get sectionBattery;

  /// No description provided for @audioQuality.
  ///
  /// In en, this message translates to:
  /// **'Audio quality'**
  String get audioQuality;

  /// No description provided for @qualityAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get qualityAuto;

  /// No description provided for @qualityMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get qualityMax;

  /// No description provided for @qualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get qualityHigh;

  /// No description provided for @qualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get qualityMedium;

  /// No description provided for @qualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get qualityLow;

  /// No description provided for @qualityAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Follows the measured connection speed (Low to High)'**
  String get qualityAutoDesc;

  /// No description provided for @qualityMaxDesc.
  ///
  /// In en, this message translates to:
  /// **'Best stream available (Opus 160 kbit/s on Android)'**
  String get qualityMaxDesc;

  /// No description provided for @qualityHighDesc.
  ///
  /// In en, this message translates to:
  /// **'AAC 128 kbit/s, decoded by the phone\'s chip'**
  String get qualityHighDesc;

  /// No description provided for @qualityMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'About 70 kbit/s'**
  String get qualityMediumDesc;

  /// No description provided for @qualityLowDesc.
  ///
  /// In en, this message translates to:
  /// **'About 50 kbit/s, the smallest download'**
  String get qualityLowDesc;

  /// No description provided for @qualityNote.
  ///
  /// In en, this message translates to:
  /// **'Songs already saved on the device replay in the quality they were saved in.'**
  String get qualityNote;

  /// No description provided for @volumeNormalization.
  ///
  /// In en, this message translates to:
  /// **'Volume normalization'**
  String get volumeNormalization;

  /// No description provided for @volumeNormalizationDesc.
  ///
  /// In en, this message translates to:
  /// **'Every song at the same loudness, no jump between a quiet and a loud one'**
  String get volumeNormalizationDesc;

  /// No description provided for @equalizer.
  ///
  /// In en, this message translates to:
  /// **'Equalizer'**
  String get equalizer;

  /// No description provided for @equalizerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get equalizerOff;

  /// No description provided for @equalizerOnPreset.
  ///
  /// In en, this message translates to:
  /// **'On · {preset}'**
  String equalizerOnPreset(String preset);

  /// No description provided for @equalizerUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Android only for now'**
  String get equalizerUnsupported;

  /// No description provided for @useEqualizer.
  ///
  /// In en, this message translates to:
  /// **'Use the equalizer'**
  String get useEqualizer;

  /// No description provided for @equalizerPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get equalizerPresets;

  /// No description provided for @equalizerBands.
  ///
  /// In en, this message translates to:
  /// **'Bands'**
  String get equalizerBands;

  /// No description provided for @equalizerResetFlat.
  ///
  /// In en, this message translates to:
  /// **'Reset to flat'**
  String get equalizerResetFlat;

  /// No description provided for @equalizerNote.
  ///
  /// In en, this message translates to:
  /// **'Applied on the phone by Android\'s audio effects, to Osound only. The bands depend on your phone.'**
  String get equalizerNote;

  /// No description provided for @equalizerIosNote.
  ///
  /// In en, this message translates to:
  /// **'The equalizer works on Android only for now: on iPhone, the system player Osound uses doesn\'t accept audio effects.'**
  String get equalizerIosNote;

  /// No description provided for @equalizerRestartNote.
  ///
  /// In en, this message translates to:
  /// **'Restart Osound to turn on the audio effects (they were off at launch).'**
  String get equalizerRestartNote;

  /// No description provided for @eqPresetFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get eqPresetFlat;

  /// No description provided for @eqPresetBassBoost.
  ///
  /// In en, this message translates to:
  /// **'Bass boost'**
  String get eqPresetBassBoost;

  /// No description provided for @eqPresetTrebleBoost.
  ///
  /// In en, this message translates to:
  /// **'Treble boost'**
  String get eqPresetTrebleBoost;

  /// No description provided for @eqPresetVocal.
  ///
  /// In en, this message translates to:
  /// **'Vocals'**
  String get eqPresetVocal;

  /// No description provided for @eqPresetRock.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get eqPresetRock;

  /// No description provided for @eqPresetPop.
  ///
  /// In en, this message translates to:
  /// **'Pop'**
  String get eqPresetPop;

  /// No description provided for @eqPresetElectronic.
  ///
  /// In en, this message translates to:
  /// **'Electronic'**
  String get eqPresetElectronic;

  /// No description provided for @eqPresetClassical.
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get eqPresetClassical;

  /// No description provided for @eqPresetAcoustic.
  ///
  /// In en, this message translates to:
  /// **'Acoustic'**
  String get eqPresetAcoustic;

  /// No description provided for @eqPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get eqPresetCustom;

  /// No description provided for @volumeLimiter.
  ///
  /// In en, this message translates to:
  /// **'Volume limiter'**
  String get volumeLimiter;

  /// No description provided for @limiterOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get limiterOff;

  /// No description provided for @limiterValue.
  ///
  /// In en, this message translates to:
  /// **'Max {db} dBFS'**
  String limiterValue(String db);

  /// No description provided for @limiterLevel.
  ///
  /// In en, this message translates to:
  /// **'Maximum output level'**
  String get limiterLevel;

  /// No description provided for @limiterNone.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get limiterNone;

  /// No description provided for @limiterChoice.
  ///
  /// In en, this message translates to:
  /// **'{db} dBFS'**
  String limiterChoice(String db);

  /// No description provided for @limiterExplain.
  ///
  /// In en, this message translates to:
  /// **'Osound keeps its own digital output at or below this level, the same on every device, pair of headphones or speaker. 0 dBFS is the loudest a digital signal can be; each −6 dB halves it.'**
  String get limiterExplain;

  /// No description provided for @limiterHonest.
  ///
  /// In en, this message translates to:
  /// **'What it can\'t do: an app can\'t measure the real loudness in your ears (dB SPL). That depends on your headphones and the system volume, and needs calibrated hardware (like Pixel Buds or the system \"sound dose\" feature of some phones).'**
  String get limiterHonest;

  /// No description provided for @hearingProtection.
  ///
  /// In en, this message translates to:
  /// **'Hearing protection (system)'**
  String get hearingProtection;

  /// No description provided for @soundDoseAndroid.
  ///
  /// In en, this message translates to:
  /// **'On phones that support it, Android warns you when listening has been too loud for too long (sound dose) and can lower the volume. Osound\'s playback counts toward it like any music app.'**
  String get soundDoseAndroid;

  /// No description provided for @soundDoseIos.
  ///
  /// In en, this message translates to:
  /// **'On iPhone: Settings → Sounds & Haptics → Headphone Safety, to reduce loud audio and get headphone notifications. Osound\'s playback counts toward it like any music app.'**
  String get soundDoseIos;

  /// No description provided for @openSoundSettings.
  ///
  /// In en, this message translates to:
  /// **'Open sound settings'**
  String get openSoundSettings;

  /// No description provided for @closeBehavior.
  ///
  /// In en, this message translates to:
  /// **'In the background'**
  String get closeBehavior;

  /// No description provided for @closeIdle.
  ///
  /// In en, this message translates to:
  /// **'Stop after 5 min with nothing playing'**
  String get closeIdle;

  /// No description provided for @closeIdleDesc.
  ///
  /// In en, this message translates to:
  /// **'Default. Music keeps playing in the background'**
  String get closeIdleDesc;

  /// No description provided for @closeWindow.
  ///
  /// In en, this message translates to:
  /// **'Stop when its window is closed'**
  String get closeWindow;

  /// No description provided for @closeWindowDesc.
  ///
  /// In en, this message translates to:
  /// **'Swiped away from recent apps: everything stops, music too'**
  String get closeWindowDesc;

  /// No description provided for @closeLeave.
  ///
  /// In en, this message translates to:
  /// **'Stop as soon as it leaves the screen'**
  String get closeLeave;

  /// No description provided for @closeLeaveDesc.
  ///
  /// In en, this message translates to:
  /// **'Home button, other app or screen off: music stops too'**
  String get closeLeaveDesc;

  /// No description provided for @settingsPresets.
  ///
  /// In en, this message translates to:
  /// **'Settings presets'**
  String get settingsPresets;

  /// No description provided for @settingsPresetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Battery saver, performance, compatibility, your own'**
  String get settingsPresetsDesc;

  /// No description provided for @readyPresets.
  ///
  /// In en, this message translates to:
  /// **'Ready-made presets'**
  String get readyPresets;

  /// No description provided for @presetBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery saver'**
  String get presetBattery;

  /// No description provided for @presetBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Medium quality, no equalizer, fewer animations, bigger cache'**
  String get presetBatteryDesc;

  /// No description provided for @presetPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get presetPerformance;

  /// No description provided for @presetPerformanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Max quality, biggest cache, app kept ready in the background'**
  String get presetPerformanceDesc;

  /// No description provided for @presetCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get presetCompatibility;

  /// No description provided for @presetCompatibilityDesc.
  ///
  /// In en, this message translates to:
  /// **'AAC 128 kbit/s and no audio effects, for phones where playback has trouble'**
  String get presetCompatibilityDesc;

  /// No description provided for @yourPresets.
  ///
  /// In en, this message translates to:
  /// **'Your presets'**
  String get yourPresets;

  /// No description provided for @customPresetName.
  ///
  /// In en, this message translates to:
  /// **'Custom #{number}'**
  String customPresetName(int number);

  /// No description provided for @presetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get presetEmpty;

  /// No description provided for @presetSaveCurrent.
  ///
  /// In en, this message translates to:
  /// **'Save current settings here'**
  String get presetSaveCurrent;

  /// No description provided for @presetApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get presetApply;

  /// No description provided for @presetRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get presetRename;

  /// No description provided for @presetNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetNameTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @presetApplied.
  ///
  /// In en, this message translates to:
  /// **'“{name}” applied'**
  String presetApplied(String name);

  /// No description provided for @presetSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved in “{name}”'**
  String presetSaved(String name);

  /// No description provided for @presetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get presetDeleted;

  /// No description provided for @presetsExportImport.
  ///
  /// In en, this message translates to:
  /// **'Export and import'**
  String get presetsExportImport;

  /// No description provided for @presetsExport.
  ///
  /// In en, this message translates to:
  /// **'Export to a file'**
  String get presetsExport;

  /// No description provided for @presetsImport.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get presetsImport;

  /// No description provided for @presetsShareNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is stored on a server: a file is how to move your presets to a new device or share them with the community. Language, audio source, history and privacy settings are never part of a preset.'**
  String get presetsShareNote;

  /// No description provided for @presetsExported.
  ///
  /// In en, this message translates to:
  /// **'Presets exported'**
  String get presetsExported;

  /// No description provided for @presetsNothingToExport.
  ///
  /// In en, this message translates to:
  /// **'Save a preset first'**
  String get presetsNothingToExport;

  /// No description provided for @presetsImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 preset imported} other{{count} presets imported}}'**
  String presetsImported(int count);

  /// No description provided for @presetsImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t an Osound presets file'**
  String get presetsImportInvalid;

  /// No description provided for @presetsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import presets?'**
  String get presetsImportTitle;

  /// No description provided for @presetsImportMessage.
  ///
  /// In en, this message translates to:
  /// **'The file\'s presets replace yours in the same slots: {slots}.'**
  String presetsImportMessage(String slots);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @presetsFileError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use the file'**
  String get presetsFileError;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat: off'**
  String get repeatOff;

  /// No description provided for @repeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get repeatAll;

  /// No description provided for @repeatOne.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get repeatOne;

  /// No description provided for @backupLibrary.
  ///
  /// In en, this message translates to:
  /// **'Back up the library'**
  String get backupLibrary;

  /// No description provided for @backupLibraryDesc.
  ///
  /// In en, this message translates to:
  /// **'Favorites, playlists, history and settings in one file'**
  String get backupLibraryDesc;

  /// No description provided for @restoreLibrary.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreLibrary;

  /// No description provided for @restoreLibraryDesc.
  ///
  /// In en, this message translates to:
  /// **'On this device or a new one'**
  String get restoreLibraryDesc;

  /// No description provided for @backupNote.
  ///
  /// In en, this message translates to:
  /// **'The file stays with you: no account, no server. Keep it somewhere safe, it holds your listening history.'**
  String get backupNote;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Library backed up'**
  String get backupSaved;

  /// No description provided for @backupFileError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t use the file'**
  String get backupFileError;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t an Osound backup'**
  String get backupInvalid;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreTitle;

  /// No description provided for @restoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Favorites, playlists and history are added to what\'s already here; nothing is deleted. The settings from the file replace yours.'**
  String get restoreMessage;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @backupSettings.
  ///
  /// In en, this message translates to:
  /// **'Your settings'**
  String get backupSettings;

  /// No description provided for @backupFavorites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 liked song} other{{count} liked songs}}'**
  String backupFavorites(int count);

  /// No description provided for @backupPlaylists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 playlist} other{{count} playlists}}'**
  String backupPlaylists(int count);

  /// No description provided for @backupHistory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 song in the history} other{{count} songs in the history}}'**
  String backupHistory(int count);

  /// No description provided for @restoreFrom.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}:'**
  String restoreFrom(String date);

  /// No description provided for @libraryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get libraryAdd;

  /// No description provided for @sharePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Share playlist'**
  String get sharePlaylist;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get shareAsText;

  /// No description provided for @shareAsTextHint.
  ///
  /// In en, this message translates to:
  /// **'A list of the songs to paste in any message app; Osound opens it back'**
  String get shareAsTextHint;

  /// No description provided for @shareAsFile.
  ///
  /// In en, this message translates to:
  /// **'Share as file'**
  String get shareAsFile;

  /// No description provided for @shareAsFileHint.
  ///
  /// In en, this message translates to:
  /// **'An Osound playlist file (.osound.json)'**
  String get shareAsFileHint;

  /// No description provided for @savePlaylistFile.
  ///
  /// In en, this message translates to:
  /// **'Save as file'**
  String get savePlaylistFile;

  /// No description provided for @playlistFileSaved.
  ///
  /// In en, this message translates to:
  /// **'Playlist saved'**
  String get playlistFileSaved;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the share menu'**
  String get shareFailed;

  /// No description provided for @shareMoreSongs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{…and 1 more song} other{…and {count} more songs}}'**
  String shareMoreSongs(int count);

  /// No description provided for @shareTextFooter.
  ///
  /// In en, this message translates to:
  /// **'To open it in Osound (free, ad-free): Library → + → Import a playlist → Paste, with this whole message.'**
  String get shareTextFooter;

  /// No description provided for @importPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Import a playlist'**
  String get importPlaylist;

  /// No description provided for @importPlaylistHint.
  ///
  /// In en, this message translates to:
  /// **'Shared with you, from another app, or from a link'**
  String get importPlaylistHint;

  /// No description provided for @importFromFile.
  ///
  /// In en, this message translates to:
  /// **'Open a file'**
  String get importFromFile;

  /// No description provided for @importFromFileHint.
  ///
  /// In en, this message translates to:
  /// **'Osound playlist, CSV or JSON export (Spotify, Deezer, Apple Music tools…), M3U, Apple Music text or XML'**
  String get importFromFileHint;

  /// No description provided for @importFromText.
  ///
  /// In en, this message translates to:
  /// **'Paste a link or text'**
  String get importFromText;

  /// No description provided for @importFromTextHint.
  ///
  /// In en, this message translates to:
  /// **'Public playlist link (YouTube Music, Deezer, Spotify, Apple Music), a shared Osound playlist, or one song per line'**
  String get importFromTextHint;

  /// No description provided for @importPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get importPasteHint;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @importPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Files and shared Osound playlists are read on this device. A link is read once, from the service in the link, after you confirm. Songs are then found with the search, like in the Search tab. No account, nothing kept anywhere else.'**
  String get importPrivacyNote;

  /// No description provided for @importLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Read this playlist?'**
  String get importLinkTitle;

  /// No description provided for @importLinkMessage.
  ///
  /// In en, this message translates to:
  /// **'Osound will open the public page of this playlist on {host}, once, to read its song list. {host} sees this request like a visit from a browser, without any account.'**
  String importLinkMessage(String host);

  /// No description provided for @importLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'This playlist couldn\'t be read. It may be private or deleted; an export file works for any playlist.'**
  String get importLinkNotFound;

  /// No description provided for @importNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No songs found in it. Supported: Osound playlists, CSV, JSON, M3U, Apple Music text or XML, and lists with one song per line.'**
  String get importNothingFound;

  /// No description provided for @importedPlaylistName.
  ///
  /// In en, this message translates to:
  /// **'Imported playlist'**
  String get importedPlaylistName;

  /// No description provided for @importSearchNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 song will be looked up with the search.} other{{count} songs will be looked up with the search (one search each).}}'**
  String importSearchNote(int count);

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} · {found} found'**
  String importProgress(int done, int total, int found);

  /// No description provided for @importStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and keep what was found'**
  String get importStop;

  /// No description provided for @importStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get importStopping;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Added to your library: {names}'**
  String importDone(String names);

  /// No description provided for @importNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No songs could be found'**
  String get importNoneFound;

  /// No description provided for @importResult.
  ///
  /// In en, this message translates to:
  /// **'{found} found · {missing} not found'**
  String importResult(int found, int missing);

  /// No description provided for @importMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get importMissingTitle;

  /// No description provided for @copyList.
  ///
  /// In en, this message translates to:
  /// **'Copy list'**
  String get copyList;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onThisPhone;

  /// No description provided for @onThisPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your own music files'**
  String get onThisPhoneEmpty;

  /// No description provided for @localSongsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Music files from this device play here, offline, alongside everything else: favorites, playlists, queue. Pick them in the file picker; Osound keeps its own copy, so no storage permission is needed.'**
  String get localSongsEmpty;

  /// No description provided for @addLocalSongs.
  ///
  /// In en, this message translates to:
  /// **'Add music files'**
  String get addLocalSongs;

  /// No description provided for @addLocalSongsHint.
  ///
  /// In en, this message translates to:
  /// **'Songs stored on this device, played offline'**
  String get addLocalSongsHint;

  /// No description provided for @addingLocalSongs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Adding 1 file…} other{Adding {count} files…}}'**
  String addingLocalSongs(int count);

  /// No description provided for @localSongsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 song added} other{{count} songs added}}'**
  String localSongsAdded(int count);

  /// No description provided for @localSongsAlreadyThere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 already there} other{{count} already there}}'**
  String localSongsAlreadyThere(int count);

  /// No description provided for @localSongsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 format not supported} other{{count} formats not supported}}'**
  String localSongsUnsupported(int count);

  /// No description provided for @localSongsFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 couldn\'t be copied} other{{count} couldn\'t be copied}}'**
  String localSongsFailed(int count);

  /// No description provided for @removeLocalSong.
  ///
  /// In en, this message translates to:
  /// **'Remove from Osound'**
  String get removeLocalSong;

  /// No description provided for @removeLocalSongTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this song?'**
  String get removeLocalSongTitle;

  /// No description provided for @removeLocalSongMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed from Osound, its playlists and favorites. The original file on your device stays where it is.'**
  String removeLocalSongMessage(String title);

  /// No description provided for @errorLocalFileMissing.
  ///
  /// In en, this message translates to:
  /// **'This song\'s file is no longer in Osound. Add it again from Library → On this device.'**
  String get errorLocalFileMissing;

  /// No description provided for @dataLocalSongsText.
  ///
  /// In en, this message translates to:
  /// **'{songs} from your own music files, copied into Osound ({size}). Played offline, never sent anywhere. Deleting removes Osound\'s copies (and these songs from your playlists and favorites), not your original files.'**
  String dataLocalSongsText(String songs, String size);

  /// No description provided for @clearLocalSongsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete songs from this device?'**
  String get clearLocalSongsTitle;

  /// No description provided for @clearLocalSongsMessage.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s copies of your music files are deleted, and those songs leave your playlists and favorites. Your original files are not touched.'**
  String get clearLocalSongsMessage;

  /// No description provided for @localSongsCleared.
  ///
  /// In en, this message translates to:
  /// **'Songs from this device deleted'**
  String get localSongsCleared;

  /// No description provided for @infinitePlay.
  ///
  /// In en, this message translates to:
  /// **'Infinite play'**
  String get infinitePlay;

  /// No description provided for @infinitePlayDesc.
  ///
  /// In en, this message translates to:
  /// **'When the queue ends, Osound keeps going with similar songs you haven\'t heard yet. Not used while repeat is on.'**
  String get infinitePlayDesc;

  /// No description provided for @transitions.
  ///
  /// In en, this message translates to:
  /// **'Transitions'**
  String get transitions;

  /// No description provided for @transitionsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get transitionsOff;

  /// No description provided for @transitionsSummary.
  ///
  /// In en, this message translates to:
  /// **'Crossfade {seconds} s'**
  String transitionsSummary(int seconds);

  /// No description provided for @transitionsSmoothOnly.
  ///
  /// In en, this message translates to:
  /// **'Gentle fades only'**
  String get transitionsSmoothOnly;

  /// No description provided for @crossfade.
  ///
  /// In en, this message translates to:
  /// **'Crossfade between songs'**
  String get crossfade;

  /// No description provided for @crossfadeDesc.
  ///
  /// In en, this message translates to:
  /// **'The end of a song blends into the next one. Turned off between songs of the same album, so albums meant to play without gaps stay intact.'**
  String get crossfadeDesc;

  /// No description provided for @crossfadeLength.
  ///
  /// In en, this message translates to:
  /// **'Crossfade length'**
  String get crossfadeLength;

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsValue(int seconds);

  /// No description provided for @smoothControls.
  ///
  /// In en, this message translates to:
  /// **'Gentle fades on play, pause and skip'**
  String get smoothControls;

  /// No description provided for @smoothControlsDesc.
  ///
  /// In en, this message translates to:
  /// **'The sound fades in and out instead of cutting abruptly.'**
  String get smoothControlsDesc;

  /// No description provided for @fadeLength.
  ///
  /// In en, this message translates to:
  /// **'Fade length'**
  String get fadeLength;

  /// No description provided for @millisecondsValue.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String millisecondsValue(int ms);

  /// No description provided for @transitionsNote.
  ///
  /// In en, this message translates to:
  /// **'The crossfade plays the end of the song from its copy on the device, which Osound downloads in full at the start of each song: no extra network or battery. Unplugging headphones still pauses at once.'**
  String get transitionsNote;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get themeStyle;

  /// No description provided for @themeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get themeClassic;

  /// No description provided for @themeClassicDesc.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s dark theme. Black saves battery on OLED screens.'**
  String get themeClassicDesc;

  /// No description provided for @themeColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get themeColors;

  /// No description provided for @themeColorsDesc.
  ///
  /// In en, this message translates to:
  /// **'Your accent and background colors, dark or light.'**
  String get themeColorsDesc;

  /// No description provided for @themeArtwork.
  ///
  /// In en, this message translates to:
  /// **'Follows the song'**
  String get themeArtwork;

  /// No description provided for @themeArtworkDesc.
  ///
  /// In en, this message translates to:
  /// **'The accent color comes from the playing song\'s artwork.'**
  String get themeArtworkDesc;

  /// No description provided for @themeImage.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get themeImage;

  /// No description provided for @themeImageDesc.
  ///
  /// In en, this message translates to:
  /// **'A background picture; the app\'s colors are taken from it.'**
  String get themeImageDesc;

  /// No description provided for @themeAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get themeAccent;

  /// No description provided for @themeOtherColor.
  ///
  /// In en, this message translates to:
  /// **'Any other color'**
  String get themeOtherColor;

  /// No description provided for @themeBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get themeBackground;

  /// No description provided for @themeContrastNote.
  ///
  /// In en, this message translates to:
  /// **'Colors are checked for contrast: an accent too close to the background is made lighter or darker so text and buttons stay readable.'**
  String get themeContrastNote;

  /// No description provided for @themePicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get themePicture;

  /// No description provided for @themeBlur.
  ///
  /// In en, this message translates to:
  /// **'Blur the picture'**
  String get themeBlur;

  /// No description provided for @themeBlurDesc.
  ///
  /// In en, this message translates to:
  /// **'Lists are easier to read on a blurred picture.'**
  String get themeBlurDesc;

  /// No description provided for @themePictureNote.
  ///
  /// In en, this message translates to:
  /// **'The picture is veiled so text always reads well, and drawn only once: themes cost no extra battery. Your photo is copied into Osound\'s storage on this device and never leaves it.'**
  String get themePictureNote;

  /// No description provided for @themePhotoError.
  ///
  /// In en, this message translates to:
  /// **'This picture can\'t be used'**
  String get themePhotoError;

  /// No description provided for @pictureSakura.
  ///
  /// In en, this message translates to:
  /// **'Cherry blossoms'**
  String get pictureSakura;

  /// No description provided for @pictureStars.
  ///
  /// In en, this message translates to:
  /// **'Starry night'**
  String get pictureStars;

  /// No description provided for @pictureAurora.
  ///
  /// In en, this message translates to:
  /// **'Northern lights'**
  String get pictureAurora;

  /// No description provided for @pictureSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get pictureSunset;

  /// No description provided for @pictureOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get pictureOcean;

  /// No description provided for @pictureMountains.
  ///
  /// In en, this message translates to:
  /// **'Misty mountains'**
  String get pictureMountains;

  /// No description provided for @pictureYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get pictureYourPhoto;

  /// No description provided for @tooManySkips.
  ///
  /// In en, this message translates to:
  /// **'Too many quick skips: please let this song play at least {seconds} s'**
  String tooManySkips(int seconds);

  /// No description provided for @closeIdleDescDesktop.
  ///
  /// In en, this message translates to:
  /// **'Default. Closing the window while music plays keeps it playing (the window is minimized); with nothing playing, Osound quits'**
  String get closeIdleDescDesktop;

  /// No description provided for @closeWindowDescDesktop.
  ///
  /// In en, this message translates to:
  /// **'Closing the window quits Osound, music too'**
  String get closeWindowDescDesktop;

  /// No description provided for @closeLeaveDescDesktop.
  ///
  /// In en, this message translates to:
  /// **'Minimizing or closing the window: music stops too'**
  String get closeLeaveDescDesktop;

  /// No description provided for @updatesNoteDesktop.
  ///
  /// In en, this message translates to:
  /// **'Checked when the app starts (once, not continuously), only from the official On55db-F/Osound repository. On a computer, “Download” opens the release page: take the file for your system and install it over the current version. Your favorites, playlists and settings are kept.'**
  String get updatesNoteDesktop;

  /// No description provided for @updateDesktopKeepsData.
  ///
  /// In en, this message translates to:
  /// **'Install the new version over this one: your favorites, playlists and settings are kept.'**
  String get updateDesktopKeepsData;

  /// No description provided for @downloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadUpdate;

  /// No description provided for @protUpdatesDesktop.
  ///
  /// In en, this message translates to:
  /// **'Only looked for in the official repository, over HTTPS. On a computer, Osound never installs anything by itself: you download the new version from its release page.'**
  String get protUpdatesDesktop;

  /// No description provided for @protBackupDesktop.
  ///
  /// In en, this message translates to:
  /// **'Osound\'s data stays in its own folder on this computer and is never sent to a cloud. To move your library, use the backup file in Settings.'**
  String get protBackupDesktop;

  /// No description provided for @equalizerDesktopNote.
  ///
  /// In en, this message translates to:
  /// **'The equalizer works on Android only for now: on computers, Osound\'s player doesn\'t apply audio effects yet.'**
  String get equalizerDesktopNote;

  /// No description provided for @soundDoseDesktop.
  ///
  /// In en, this message translates to:
  /// **'On a computer, use the limiter above and keep the system volume reasonable: most systems don\'t measure how loud your headphones are.'**
  String get soundDoseDesktop;

  /// No description provided for @copyAsText.
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get copyAsText;

  /// No description provided for @shareTextCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied: paste it in any app or message'**
  String get shareTextCopied;

  /// No description provided for @sourcePipePipeTitle.
  ///
  /// In en, this message translates to:
  /// **'PipePipe'**
  String get sourcePipePipeTitle;

  /// No description provided for @sourcePipePipeDesc.
  ///
  /// In en, this message translates to:
  /// **'Recommended. PipePipe extractors first; public Invidious instances only after 2 failed attempts'**
  String get sourcePipePipeDesc;

  /// No description provided for @sourcePipePipeLabel.
  ///
  /// In en, this message translates to:
  /// **'PipePipe · recommended'**
  String get sourcePipePipeLabel;

  /// No description provided for @sourcePipePipeInfo.
  ///
  /// In en, this message translates to:
  /// **'PipePipe first, then Invidious'**
  String get sourcePipePipeInfo;

  /// No description provided for @sourcePipePipeInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'PipePipe finds the sound on this device. If it fails twice for a song, a public Invidious instance takes over.'**
  String get sourcePipePipeInfoDesc;

  /// No description provided for @sourcePipePipeNotHere.
  ///
  /// In en, this message translates to:
  /// **'PipePipe only works on Android for now: on this device, the public Invidious instances are used.'**
  String get sourcePipePipeNotHere;

  /// No description provided for @dataServerPipePipe.
  ///
  /// In en, this message translates to:
  /// **'PipePipe mode: the ID of the song you play, sent to YouTube by PipePipe, on this device. After 2 failed attempts, it is sent to a public Invidious instance instead.'**
  String get dataServerPipePipe;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
