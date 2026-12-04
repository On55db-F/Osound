// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get delete => 'Löschen';

  @override
  String get clear => 'Löschen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get create => 'Erstellen';

  @override
  String get continueAction => 'Weiter';

  @override
  String get actionView => 'Ansehen';

  @override
  String get actionDetails => 'Details';

  @override
  String get actionRenew => 'Erneuern';

  @override
  String get error => 'Fehler';

  @override
  String get options => 'Optionen';

  @override
  String get advanced => 'Erweitert';

  @override
  String get languageScreenTitle => 'Wähle deine Sprache';

  @override
  String get languageScreenNote =>
      'Du kannst sie später in den Einstellungen ändern.';

  @override
  String get language => 'Sprache';

  @override
  String get startupFailed =>
      'Osound konnte nicht starten.\nSchließe die App und öffne sie erneut.';

  @override
  String get notificationChannelName => 'Audiowiedergabe';

  @override
  String get notificationChannelDescription => 'Osound-Wiedergabesteuerung';

  @override
  String get tabHome => 'Start';

  @override
  String get tabSearch => 'Suche';

  @override
  String get tabLibrary => 'Bibliothek';

  @override
  String updatedTo(String version) {
    return 'Osound wurde auf Version $version aktualisiert';
  }

  @override
  String updateAvailable(String version) {
    return 'Osound $version ist verfügbar';
  }

  @override
  String signatureExpiresIn(String delay) {
    return 'Die Signatur von Osound läuft $delay ab: Erneuere sie in SideStore.';
  }

  @override
  String get signatureExpired =>
      'Die Signatur von Osound ist abgelaufen: Erneuere sie in SideStore.';

  @override
  String get delayExpired => 'abgelaufen';

  @override
  String delayHours(String hours) {
    return 'in $hours Std.';
  }

  @override
  String delayDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days Tagen',
      one: 'in $days Tag',
    );
    return '$_temp0';
  }

  @override
  String get greetingNight => 'Gute Nacht';

  @override
  String get greetingDay => 'Hallo';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get recommendations => 'Empfehlungen';

  @override
  String get recentlyPlayed => 'Zuletzt gehört';

  @override
  String get homeEmpty =>
      'Starte eine Suche: Was du hörst, erscheint dann hier.';

  @override
  String get searchHint => 'Titel, Künstler…';

  @override
  String get searchPrompt => 'Suche nach einem Titel oder Künstler';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get newPlaylist => 'Neue Playlist';

  @override
  String get likedSongs => 'Lieblingstitel';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '$count Titel',
    );
    return '$_temp0';
  }

  @override
  String get playlist => 'Playlist';

  @override
  String get deletePlaylistTitle => 'Playlist löschen?';

  @override
  String deletePlaylistMessage(String name) {
    return '„$name“ wird von diesem Gerät gelöscht.';
  }

  @override
  String get noSongsYet => 'Noch keine Titel';

  @override
  String get playAll => 'Alle abspielen';

  @override
  String get shuffle => 'Zufällig';

  @override
  String get playlistNotFound => 'Playlist nicht gefunden';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get playNext => 'Als Nächstes abspielen';

  @override
  String playingNext(String title) {
    return 'Als Nächstes: $title';
  }

  @override
  String get addToQueue => 'Zur Warteschlange hinzufügen';

  @override
  String get addedToQueue => 'Zur Warteschlange hinzugefügt';

  @override
  String get addToPlaylist => 'Zu einer Playlist hinzufügen';

  @override
  String get removeFromThisPlaylist => 'Aus dieser Playlist entfernen';

  @override
  String get addedToPlaylist => 'Zur Playlist hinzugefügt';

  @override
  String get playlistNameHint => 'Name der Playlist';

  @override
  String get nothingPlaying => 'Es wird nichts abgespielt';

  @override
  String get nowPlaying => 'WIRD GESPIELT';

  @override
  String get queue => 'Warteschlange';

  @override
  String get queueEmpty => 'Die Warteschlange ist leer';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get previous => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get playbackDiagnostics => 'Wiedergabediagnose';

  @override
  String get copy => 'Kopieren';

  @override
  String get diagnosticsCopied => 'Diagnose kopiert';

  @override
  String get diagnosticsNote =>
      'Bleibt auf deinem Gerät: Nichts wird gespeichert oder gesendet. Kopiere es, um ein Problem zu melden. Die Protokollzeilen sind auf Französisch, der Sprache des Entwicklers.';

  @override
  String get diagnosticsEmpty => 'Noch nichts. Spiel einen Titel ab.';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get playbackFailed => 'Wiedergabe fehlgeschlagen. Tippe für Details.';

  @override
  String get errorNetwork =>
      'Keine Verbindung. Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get errorServer =>
      'Der Musikdienst antwortet nicht richtig. Versuche es später erneut.';

  @override
  String errorServerCode(String code) {
    return 'Der Musikdienst antwortet nicht richtig ($code). Versuche es später erneut.';
  }

  @override
  String get errorParse =>
      'Unerwartete Antwort des Dienstes. Möglicherweise ist ein App-Update nötig.';

  @override
  String errorUnavailable(String detail) {
    return 'Dieser Titel kann nicht abgespielt werden ($detail).';
  }

  @override
  String get errorNoServer =>
      'Gerade antwortet kein Wiedergabe-Server: YouTube blockiert die öffentlichen Server. Versuche es in ein paar Minuten erneut oder trage in den Einstellungen deinen eigenen Invidious-Server ein (Audioquelle).';

  @override
  String get errorUnexpected => 'Ein unerwarteter Fehler ist aufgetreten.';

  @override
  String playerError(String title, String message) {
    return '„$title“: $message';
  }

  @override
  String get installCancelled => 'Installation abgebrochen.';

  @override
  String get installConflict =>
      'Android hat das Update abgelehnt: Die installierte Version ist nicht mit dem offiziellen Schlüssel signiert. Installiere diese Version manuell von GitHub (ein letztes Deinstallieren ist nötig).';

  @override
  String get installStorage => 'Nicht genügend Speicherplatz.';

  @override
  String get installFailed => 'Die Installation ist fehlgeschlagen.';

  @override
  String downloadFailed(String detail) {
    return 'Download fehlgeschlagen ($detail)';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'Unerwarteter Fehler: $detail';
  }

  @override
  String installedVersion(String version) {
    return 'Installierte Version: $version';
  }

  @override
  String get whatsNew => 'Neuigkeiten';

  @override
  String get noReleaseNotes => 'Keine Notizen zu dieser Version.';

  @override
  String get updateKeepsData =>
      'Deine Favoriten, Playlists, dein Verlauf und deine Einstellungen bleiben erhalten.';

  @override
  String get updateSideStoreKeepsData =>
      'SideStore öffnet sich und installiert die neue Version über die aktuelle App. Deine Favoriten, Playlists, dein Verlauf und deine Einstellungen bleiben erhalten.';

  @override
  String downloadingPercent(String percent) {
    return 'Wird heruntergeladen… $percent %';
  }

  @override
  String get verifyingUpdate => 'Datei und Signatur werden geprüft…';

  @override
  String get installingUpdate =>
      'Android bittet dich, das Update zu bestätigen. Die App schließt sich während der Installation: Öffne sie danach wieder.';

  @override
  String get needsInstallPermission =>
      'Um das Update zu installieren, erlaube Osound, Apps zu installieren („Unbekannte Quellen“), komm dann hierher zurück und tippe auf „Installieren“.';

  @override
  String get later => 'Später';

  @override
  String get skipThisVersion => 'Diese Version überspringen';

  @override
  String get allow => 'Erlauben';

  @override
  String get install => 'Installieren';

  @override
  String get viewOnGitHub => 'Auf GitHub ansehen';

  @override
  String get updateAction => 'Aktualisieren';

  @override
  String get updateErrorVersion => 'App-Version nicht lesbar';

  @override
  String get updateErrorNoFile =>
      'Keine passende Datei für dieses Gerät in dieser Version';

  @override
  String updateErrorDownload(String detail) {
    return 'Download unterbrochen ($detail)';
  }

  @override
  String updateErrorInstall(String detail) {
    return 'Installation nicht möglich ($detail)';
  }

  @override
  String get verifyMissing => 'Heruntergeladene Datei nicht gefunden';

  @override
  String get verifyCorrupt =>
      'Die heruntergeladene Datei ist beschädigt (abweichender SHA-256-Fingerabdruck)';

  @override
  String get verifyNotAnApp => 'Diese Datei ist keine gültige Android-App';

  @override
  String verifyNotOsound(String name) {
    return 'Diese Datei ist nicht Osound ($name)';
  }

  @override
  String verifyWrongVersion(String version) {
    return 'Unerwartete Version in der Datei ($version)';
  }

  @override
  String get verifyUnreadableSignature =>
      'Die Signatur der App kann nicht gelesen werden';

  @override
  String get verifySignatureMismatch =>
      'Signatur weicht von der installierten App ab: Update abgelehnt';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get channelAllShort => 'Alle Versionen';

  @override
  String get channelMinorShort => 'Nur neue Funktionen';

  @override
  String get channelMajorShort => 'Nur große Versionen';

  @override
  String get channelManualShort => 'Manuell (keine automatische Prüfung)';

  @override
  String get channelAll => 'Alle';

  @override
  String get channelMinor => 'Kleinere';

  @override
  String get channelMajor => 'Große';

  @override
  String get channelManual => 'Manuell';

  @override
  String get channelAllDesc =>
      'Jede neue Version, kleine Korrekturen inklusive (Standard)';

  @override
  String get channelMinorDesc =>
      'Neue Funktionen (0.6.0, 1.0.0…), ohne die kleinen Korrekturen (0.6.1)';

  @override
  String get channelMajorDesc => 'Nur große Versionen (1.0.0, 2.0.0…)';

  @override
  String get channelManualDesc =>
      'Keine automatische Prüfung: Die Schaltfläche öffnet die Versionsseite auf GitHub';

  @override
  String get upToDate => 'Osound ist auf dem neuesten Stand';

  @override
  String get checkFailed => 'Prüfung gerade nicht möglich';

  @override
  String get skippedForgotten => 'Diese Version wird wieder angeboten';

  @override
  String get updatesNoteIos =>
      'Wird beim Start der App geprüft (einmal, nicht dauerhaft), nur aus dem offiziellen Repository On55db-F/Osound. Auf dem iPhone übergibt „Aktualisieren“ die neue Version an SideStore, das sie über die aktuelle App installiert und deine Daten behält.';

  @override
  String get updatesNoteAndroid =>
      'Wird beim Start der App geprüft (einmal, nicht dauerhaft), nur aus dem offiziellen Repository On55db-F/Osound. Vor der Installation wird die Datei geprüft: SHA-256-Fingerabdruck, Paketname, Version und derselbe Signaturschlüssel wie bei der installierten App. Deine Favoriten, Playlists und Einstellungen bleiben erhalten.';

  @override
  String get openReleasesOnGitHub => 'Versionen auf GitHub öffnen';

  @override
  String get checkForUpdate => 'Nach Updates suchen';

  @override
  String signatureValidUntil(String date, String delay) {
    return 'Signatur gültig bis $date ($delay)';
  }

  @override
  String get signatureRenewHint =>
      'SideStore erneuert sie vor Ablauf selbst (LocalDevVPN verbunden). Tippe, um SideStore zu öffnen und sie zu erneuern.';

  @override
  String get addSideStoreSource => 'Osound-Quelle zu SideStore hinzufügen';

  @override
  String get addSideStoreSourceDesc =>
      'SideStore zeigt Osound und seine Updates an und erneuert die Signatur der App alle 7 Tage.';

  @override
  String get unskipVersion => 'Übersprungene Version wieder anbieten';

  @override
  String unskipVersionDesc(String version) {
    return 'Version $version: wird wieder angeboten';
  }

  @override
  String get audioSource => 'Audioquelle';

  @override
  String get sourceAutoLabel => 'Automatisch klassisch';

  @override
  String get sourceManualUnset => 'Mein Server (noch nicht gewählt)';

  @override
  String sourceManualHost(String host) {
    return 'Mein Server: $host';
  }

  @override
  String get sourceOffLabel => 'Direkt über YouTube';

  @override
  String get serverAddressRefused =>
      'Adresse abgelehnt. Sie muss mit https:// beginnen (http:// nur für einen Server in deinem lokalen Netzwerk), ohne Benutzername oder Passwort. Beispiel: https://invidious.example.org';

  @override
  String serverSaved(String name) {
    return 'Server gespeichert: $name';
  }

  @override
  String serverNotRecognized(String detail) {
    return 'Server nicht erkannt: $detail';
  }

  @override
  String get instancesFetchFailed => 'Liste kann gerade nicht abgerufen werden';

  @override
  String instancesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Instanzen verfügbar',
      one: '$count Instanz verfügbar',
    );
    return '$_temp0';
  }

  @override
  String get audioSourceNote =>
      'Suche und Cover kommen von YouTube Music. Den Ton findet PipePipe auf Android, oder er läuft über einen Invidious-Server, ein freies Projekt, das sich selbst um die Schutzmaßnahmen von YouTube kümmert. Die Audioqualität ist in jedem Fall gleich.';

  @override
  String get sourceAutoTitle => 'Automatisch klassisch';

  @override
  String get sourceAutoDesc =>
      'Zweitrangig. Öffentliche Invidious-Instanzen aus ihrer offiziellen Liste';

  @override
  String get sourceManualTitle => 'Mein Server';

  @override
  String get sourceManualDesc =>
      'Eine Invidious-Instanz deiner Wahl (zum Beispiel deine eigene)';

  @override
  String get sourceOffTitle => 'Aus';

  @override
  String get sourceOffDesc => 'Direkt über YouTube, ohne Server dazwischen';

  @override
  String get instancesNotFetched => 'Liste noch nicht abgerufen';

  @override
  String instancesKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bekannte Instanzen',
      one: '$count bekannte Instanz',
    );
    return '$_temp0';
  }

  @override
  String get instancesAutoUpdated =>
      'Die Liste wird jeden Tag automatisch aktualisiert';

  @override
  String lastInstance(String host) {
    return 'Zuletzt verwendete Instanz: $host';
  }

  @override
  String get refreshList => 'Liste aktualisieren';

  @override
  String get serverAddress => 'Serveradresse';

  @override
  String get serverAddressHint => 'https://invidious.example.org';

  @override
  String get serverAddressHelper => 'Die Adresse deiner Invidious-Instanz';

  @override
  String get testAndSave => 'Testen und speichern';

  @override
  String get audioSourcePrivacy =>
      'Datenschutz: Der gewählte Server sieht, welche Titel du hörst, und deine IP-Adresse, wie YouTube. Osound sendet ihm sonst nichts.';

  @override
  String get decimalSeparator => ',';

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
  String get historySize => 'Verlaufsgröße';

  @override
  String get clearHistoryTitle => 'Verlauf löschen?';

  @override
  String get clearHistoryMessage =>
      'Die Liste der zuletzt gehörten Titel wird gelöscht.';

  @override
  String get historyCleared => 'Verlauf gelöscht';

  @override
  String get clearAudioCacheTitle => 'Audio-Cache leeren?';

  @override
  String get clearAudioCacheMessage =>
      'Bereits heruntergeladene Titel werden beim nächsten Abspielen erneut geladen (der aktuelle Titel bleibt erhalten).';

  @override
  String get emptyAction => 'Leeren';

  @override
  String bytesFreed(String size) {
    return '$size freigegeben';
  }

  @override
  String get maxAudioCacheSize => 'Maximale Größe des Audio-Caches';

  @override
  String cacheLimitChoice(String size, String count) {
    return '$size (etwa $count Titel)';
  }

  @override
  String get resetSettingsTitle => 'Einstellungen zurücksetzen?';

  @override
  String get resetSettingsMessage =>
      'Alle Einstellungen werden auf ihren Standardwert zurückgesetzt. Bibliothek, Verlauf, Cache und Sprache bleiben erhalten.';

  @override
  String get resetAction => 'Zurücksetzen';

  @override
  String get settingsWereReset => 'Einstellungen zurückgesetzt';

  @override
  String get sectionPlayback => 'Wiedergabe';

  @override
  String get prefetchNext => 'Nächsten Titel vorladen';

  @override
  String get prefetchNextDesc =>
      'Der Anfang des nächsten Titels wird zusammen mit dem aktuellen geladen: Er startet ohne Wartezeit, ohne das Funkmodul noch einmal zu wecken.';

  @override
  String get listeningHistory => 'Hörverlauf';

  @override
  String get listeningHistoryDesc =>
      'Speichert gehörte Titel für „Zuletzt gehört“ und Empfehlungen. Er bleibt auf deinem Gerät.';

  @override
  String get clearHistory => 'Verlauf löschen';

  @override
  String get sectionStorage => 'Speicher';

  @override
  String get audioCache => 'Audio-Cache';

  @override
  String audioCacheUsage(String used, String limit) {
    return '$used von $limit belegt. Vollständig gehörte Titel laufen erneut ohne Netz.';
  }

  @override
  String get maxCacheSize => 'Maximale Cache-Größe';

  @override
  String maxCacheSizeDesc(String size) {
    return '$size. Größer = mehr Titel ohne Netz (weniger Akku und Daten).';
  }

  @override
  String get sectionPrivacy => 'Datenschutz und Sicherheit';

  @override
  String get yourData => 'Deine Daten';

  @override
  String get yourDataDesc =>
      'Was Osound speichert, wo, und was das Handy verlässt (oder nicht)';

  @override
  String get security => 'Sicherheit';

  @override
  String get securityDescOn => 'Privater Bildschirm an, Schutzmaßnahmen aktiv';

  @override
  String get securityDescOff =>
      'Privater Bildschirm, YouTube-Sitzung, Schutzmaßnahmen aktiv';

  @override
  String get sectionGeneral => 'Allgemein';

  @override
  String get reduceAnimations => 'Animationen reduzieren';

  @override
  String get reduceAnimationsDesc =>
      'Bildschirme wechseln ohne Animation. Die Handy-Einstellung „Animationen entfernen“ bewirkt dasselbe.';

  @override
  String get advancedMode => 'Erweiterter Modus';

  @override
  String get advancedModeDesc => 'Zeigt alle Einstellungen für volle Kontrolle';

  @override
  String get resetSettings => 'Einstellungen zurücksetzen';

  @override
  String get resetSettingsDesc =>
      'Standardwerte, ohne deine Bibliothek anzutasten';

  @override
  String get privateScreen => 'Privater Bildschirm';

  @override
  String get privateScreenDescIos =>
      'Verbirgt den Inhalt von Osound im App-Umschalter. iOS erlaubt nicht, Bildschirmfotos zu blockieren. Ändert nichts an der Wiedergabe.';

  @override
  String get privateScreenDescAndroid =>
      'Verbirgt Osound in den zuletzt genutzten Apps und blockiert Bildschirmfotos. Ändert nichts an der Wiedergabe.';

  @override
  String get rememberSession => 'YouTube-Sitzung merken';

  @override
  String get rememberSessionDesc =>
      'Behält die anonyme Besucher-ID, die YouTube jeder App gibt (max. 7 Tage). Aus: Sie wird gelöscht und bei jedem Start neu angefordert (erste Suche etwas langsamer).';

  @override
  String get alwaysOnProtections => 'Immer aktive Schutzmaßnahmen';

  @override
  String get protEncryptedTitle => 'Verschlüsselte Verbindungen';

  @override
  String get protEncrypted =>
      'Der gesamte Internetverkehr läuft über HTTPS. Unverschlüsseltes HTTP wird nur für einen Server in deinem lokalen Netzwerk akzeptiert.';

  @override
  String get protUpdatesTitle => 'Geprüfte Updates';

  @override
  String get protUpdatesIos =>
      'Nur aus dem offiziellen Repository angeboten und von SideStore mit deiner Bestätigung installiert.';

  @override
  String get protUpdatesAndroid =>
      'Nur aus dem offiziellen Repository, mit Prüfung des SHA-256-Fingerabdrucks und des Signaturschlüssels. Android fragt immer nach deiner Bestätigung.';

  @override
  String get protBackupTitle => 'Keine Cloud-Sicherung';

  @override
  String get protBackupIos =>
      'Die Daten von Osound sind von iCloud- und Computer-Backups ausgeschlossen.';

  @override
  String get protBackupAndroid =>
      'Android sichert die Daten von Osound weder in der Cloud noch kopiert es sie auf ein neues Handy.';

  @override
  String get protTrackersTitle => 'Keine Tracker';

  @override
  String get protTrackers =>
      'Keine Werbe-ID, keine Statistiken, kein Konto. Berechtigungen auf das Nötigste beschränkt.';

  @override
  String get protSettingsTitle => 'Geprüfte Einstellungen';

  @override
  String get protSettings =>
      'Ein unbekannter oder beschädigter Wert wird durch seinen Standardwert ersetzt. Eine Serveradresse wird geprüft (kein Benutzername oder Passwort darin).';

  @override
  String get protLogTitle => 'Diskretes Diagnoseprotokoll';

  @override
  String get protLog =>
      'Es bleibt auf dem Gerät und speichert nur Servernamen, nie vollständige Adressen oder Tokens.';

  @override
  String get yourDataIntro =>
      'Osound hat kein Konto, keine Werbung und keine Statistiken. Nichts wird an On55db oder an andere als die unten aufgeführten Server gesendet, und nur das, was für die Musik nötig ist.';

  @override
  String get storedOnPhone => 'Was auf deinem Gerät gespeichert ist';

  @override
  String get storedOnPhoneNote =>
      'Alles liegt im privaten Bereich der App: Andere Apps haben keinen Zugriff, nichts wird in der Cloud gesichert, und alles verschwindet, wenn du Osound deinstallierst.';

  @override
  String favoriteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Favoriten',
      one: '$count Favorit',
    );
    return '$_temp0';
  }

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Playlists',
      one: '$count Playlist',
    );
    return '$_temp0';
  }

  @override
  String dataLibraryText(String favorites, String playlists) {
    return '$favorites, $playlists. Privater Speicher der App.';
  }

  @override
  String get clearLibraryTitle => 'Bibliothek löschen?';

  @override
  String get clearLibraryMessage =>
      'Deine Favoriten, Playlists und dein Verlauf werden endgültig gelöscht.';

  @override
  String get libraryCleared => 'Bibliothek gelöscht';

  @override
  String dataHistoryText(String songs, String max, String detail) {
    return '$songs (höchstens $max). $detail';
  }

  @override
  String get historyUsedFor =>
      'Wird für „Zuletzt gehört“ und Empfehlungen genutzt.';

  @override
  String get historyOff => 'Aufzeichnung aus.';

  @override
  String dataAudioCacheText(String used, String limit) {
    return '$used von $limit. Gehörte Titel, um sie ohne Netz erneut abzuspielen. Cache-Ordner: Das System kann ihn leeren, wenn der Platz knapp wird. Auch die gemessene Lautstärke jedes gehörten Titels wird gespeichert (wenige Bytes, für die Lautstärke-Normalisierung).';
  }

  @override
  String get audioCacheEmptied => 'Audio-Cache geleert';

  @override
  String get artwork => 'Cover';

  @override
  String dataArtworkText(String size) {
    return '$size. Bilder der Titel, 60 Tage aufbewahrt. Cache-Ordner.';
  }

  @override
  String get clearArtworkTitle => 'Cover-Cache leeren?';

  @override
  String get clearArtworkMessage =>
      'Die Bilder werden erneut geladen, wenn sie angezeigt werden.';

  @override
  String get artworkCleared => 'Cover gelöscht';

  @override
  String get streamAddresses => 'Adressen der Audiostreams';

  @override
  String addressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Adressen',
      one: '$count Adresse',
    );
    return '$_temp0';
  }

  @override
  String dataStreamsText(String count) {
    return '$count. Um einen kürzlich gehörten Titel ohne neue Suche erneut zu starten. Sie laufen nach einigen Stunden von selbst ab.';
  }

  @override
  String get clearStreamsTitle => 'Stream-Adressen löschen?';

  @override
  String get clearStreamsMessage => 'Die nächsten Titel werden erneut gesucht.';

  @override
  String get streamsCleared => 'Adressen gelöscht';

  @override
  String get youtubeSession => 'YouTube-Sitzung';

  @override
  String get sessionPresent => 'Vorhanden';

  @override
  String get sessionNone => 'Keine';

  @override
  String dataSessionText(String state) {
    return '$state. Anonyme Besucher-ID, die YouTube jeder App gibt, höchstens 7 Tage gespeichert. Kein Konto.';
  }

  @override
  String get forgetSessionTitle => 'YouTube-Sitzung vergessen?';

  @override
  String get forgetSessionMessage =>
      'Bei der nächsten Suche wird eine neue anonyme Sitzung angefordert.';

  @override
  String get sessionForgotten => 'Sitzung vergessen';

  @override
  String get diagnosticsLog => 'Diagnoseprotokoll';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen',
      one: '$count Zeile',
    );
    return '$_temp0';
  }

  @override
  String dataLogText(String lines) {
    return '$lines. Ladeschritte der Titel, um ein Problem zu verstehen (🐞-Schaltfläche). Nur Servernamen, keine vollständige Adresse. Es verlässt das Gerät nur, wenn du es selbst kopierst.';
  }

  @override
  String get clearLogTitle => 'Protokoll löschen?';

  @override
  String get clearLogMessage => 'Das Diagnoseprotokoll wird geleert.';

  @override
  String get logCleared => 'Protokoll gelöscht';

  @override
  String get dataSettingsText =>
      'Deine Auswahl in den Einstellungen, einschließlich der Sprache. Privater Speicher der App. Zum Zurücksetzen: erweiterter Modus, „Einstellungen zurücksetzen“ (die Sprache bleibt).';

  @override
  String get downloadedUpdate => 'Heruntergeladenes Update';

  @override
  String get dataUpdateText =>
      'Die Datei einer neuen Version, solange sie installiert wird. Gelöscht, sobald Android sie kopiert hat, spätestens beim nächsten Start.';

  @override
  String get leavesPhone => 'Was das Gerät verlässt';

  @override
  String get leavesPhoneNote =>
      'Wie bei jeder Verbindung sieht jeder dieser Server deine IP-Adresse. Alles läuft über HTTPS.';

  @override
  String get youtubeServers => 'YouTube und YouTube Music';

  @override
  String get dataYoutubeText =>
      'Deine Suchen, die ID der gehörten Titel (für Infos, Vorschläge und Ton) und die anonyme Sitzung. Wenn der Ton nicht über einen Invidious-Server läuft, kommt er direkt von YouTube (googlevideo.com), auch mit PipePipe. Nie deine Bibliothek oder dein Verlauf.';

  @override
  String get streamServerTitle => 'Audioquelle';

  @override
  String get dataServerAuto =>
      'Modus Automatisch klassisch: die ID des gehörten Titels, an eine öffentliche Invidious-Instanz gesendet. Die Instanzliste kommt von api.invidious.io (höchstens einmal am Tag).';

  @override
  String dataServerManual(String host) {
    return 'Modus Mein Server: die ID des gehörten Titels, an $host gesendet.';
  }

  @override
  String get yourServer => 'deinen Server';

  @override
  String get dataServerOff => 'Aus: Es wird kein Zwischenserver kontaktiert.';

  @override
  String get imageServers => 'Bildserver von YouTube';

  @override
  String get dataImagesText =>
      'Die Adresse jedes angezeigten Covers (i.ytimg.com, lh3.googleusercontent.com), dank Cache nur einmal.';

  @override
  String get dataGithubManual =>
      'Updates im manuellen Modus: nur kontaktiert, wenn du die Versionsseite öffnest.';

  @override
  String get dataGithubAuto =>
      'Eine Abfrage der Osound-Versionsliste beim Start, dann der Download, wenn du ein Update installierst. Keine ID gesendet.';

  @override
  String get neverLeaves => 'Was das Handy nie verlässt';

  @override
  String get neverLeavesNote =>
      'Deine Bibliothek, dein Verlauf, deine Einstellungen und das Diagnoseprotokoll bleiben auf dem Gerät. Keine Cloud-Sicherung, keine Übertragung auf ein neues Gerät, keine Nutzungsstatistiken, keine gesendeten Absturzberichte.';

  @override
  String get clearEverything => 'Alles löschen';

  @override
  String get clearEverythingTitle => 'Alles löschen?';

  @override
  String get clearEverythingMessage =>
      'Bibliothek, Verlauf, Caches, Stream-Adressen, YouTube-Sitzung und Protokoll werden gelöscht. Deine Einstellungen bleiben erhalten.';

  @override
  String get everythingCleared => 'Alle Daten wurden gelöscht';

  @override
  String get sectionSound => 'Klang';

  @override
  String get sectionBattery => 'Akku';

  @override
  String get audioQuality => 'Audioqualität';

  @override
  String get qualityAuto => 'Automatisch';

  @override
  String get qualityMax => 'Maximal';

  @override
  String get qualityHigh => 'Hoch';

  @override
  String get qualityMedium => 'Mittel';

  @override
  String get qualityLow => 'Niedrig';

  @override
  String get qualityAutoDesc =>
      'Folgt der gemessenen Verbindungsgeschwindigkeit (Niedrig bis Hoch)';

  @override
  String get qualityMaxDesc =>
      'Bester verfügbarer Stream (Opus 160 kbit/s auf Android)';

  @override
  String get qualityHighDesc =>
      'AAC 128 kbit/s, vom Chip des Telefons dekodiert';

  @override
  String get qualityMediumDesc => 'Etwa 70 kbit/s';

  @override
  String get qualityLowDesc => 'Etwa 50 kbit/s, der kleinste Download';

  @override
  String get qualityNote =>
      'Bereits auf dem Gerät gespeicherte Titel werden in der Qualität abgespielt, in der sie gespeichert wurden.';

  @override
  String get volumeNormalization => 'Lautstärke-Normalisierung';

  @override
  String get volumeNormalizationDesc =>
      'Alle Titel gleich laut, kein Sprung zwischen leisen und lauten Titeln';

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerOff => 'Aus';

  @override
  String equalizerOnPreset(String preset) {
    return 'An · $preset';
  }

  @override
  String get equalizerUnsupported => 'Vorerst nur Android';

  @override
  String get useEqualizer => 'Equalizer verwenden';

  @override
  String get equalizerPresets => 'Voreinstellungen';

  @override
  String get equalizerBands => 'Bänder';

  @override
  String get equalizerResetFlat => 'Auf linear zurücksetzen';

  @override
  String get equalizerNote =>
      'Wird auf dem Telefon von den Android-Audioeffekten angewendet, nur auf Osound. Die Bänder hängen von deinem Telefon ab.';

  @override
  String get equalizerIosNote =>
      'Der Equalizer funktioniert vorerst nur auf Android: Auf dem iPhone akzeptiert der von Osound genutzte Systemplayer keine Audioeffekte.';

  @override
  String get equalizerRestartNote =>
      'Starte Osound neu, um die Audioeffekte einzuschalten (sie waren beim Start aus).';

  @override
  String get eqPresetFlat => 'Linear';

  @override
  String get eqPresetBassBoost => 'Bass-Boost';

  @override
  String get eqPresetTrebleBoost => 'Höhen-Boost';

  @override
  String get eqPresetVocal => 'Gesang';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetElectronic => 'Elektronisch';

  @override
  String get eqPresetClassical => 'Klassik';

  @override
  String get eqPresetAcoustic => 'Akustik';

  @override
  String get eqPresetCustom => 'Eigene';

  @override
  String get volumeLimiter => 'Lautstärkebegrenzer';

  @override
  String get limiterOff => 'Aus';

  @override
  String limiterValue(String db) {
    return 'Max. $db dBFS';
  }

  @override
  String get limiterLevel => 'Maximaler Ausgangspegel';

  @override
  String get limiterNone => 'Keine Grenze';

  @override
  String limiterChoice(String db) {
    return '$db dBFS';
  }

  @override
  String get limiterExplain =>
      'Osound hält seine eigene digitale Ausgabe auf oder unter diesem Pegel, gleich auf jedem Gerät, Kopfhörer oder Lautsprecher. 0 dBFS ist das Lauteste, was ein digitales Signal sein kann; je −6 dB halbieren es.';

  @override
  String get limiterHonest =>
      'Was er nicht kann: Eine App kann die tatsächliche Lautstärke in deinen Ohren (dB SPL) nicht messen. Sie hängt von deinen Kopfhörern und der Systemlautstärke ab und erfordert kalibrierte Hardware (wie Pixel Buds oder die „Schalldosis“-Funktion mancher Telefone).';

  @override
  String get hearingProtection => 'Gehörschutz (System)';

  @override
  String get soundDoseAndroid =>
      'Auf unterstützten Telefonen warnt Android, wenn du zu lange zu laut gehört hast (Schalldosis), und kann die Lautstärke senken. Die Wiedergabe von Osound zählt wie bei jeder Musik-App.';

  @override
  String get soundDoseIos =>
      'Auf dem iPhone: Einstellungen → Töne & Haptik → Kopfhörersicherheit, um laute Audioinhalte zu reduzieren und Mitteilungen zu erhalten. Die Wiedergabe von Osound zählt wie bei jeder Musik-App.';

  @override
  String get openSoundSettings => 'Toneinstellungen öffnen';

  @override
  String get closeBehavior => 'Im Hintergrund';

  @override
  String get closeIdle => 'Nach 5 Min. ohne Wiedergabe beenden';

  @override
  String get closeIdleDesc => 'Standard. Musik spielt im Hintergrund weiter';

  @override
  String get closeWindow => 'Beenden, wenn das Fenster geschlossen wird';

  @override
  String get closeWindowDesc =>
      'Aus den letzten Apps gewischt: alles stoppt, auch die Musik';

  @override
  String get closeLeave => 'Beenden, sobald sie den Bildschirm verlässt';

  @override
  String get closeLeaveDesc =>
      'Home-Taste, andere App oder Bildschirm aus: auch die Musik stoppt';

  @override
  String get settingsPresets => 'Einstellungsprofile';

  @override
  String get settingsPresetsDesc =>
      'Akku sparen, Leistung, Kompatibilität, eigene';

  @override
  String get readyPresets => 'Fertige Profile';

  @override
  String get presetBattery => 'Akku sparen';

  @override
  String get presetBatteryDesc =>
      'Mittlere Qualität, kein Equalizer, weniger Animationen, größerer Cache';

  @override
  String get presetPerformance => 'Leistung';

  @override
  String get presetPerformanceDesc =>
      'Maximale Qualität, größter Cache, App bleibt im Hintergrund bereit';

  @override
  String get presetCompatibility => 'Kompatibilität';

  @override
  String get presetCompatibilityDesc =>
      'AAC 128 kbit/s und keine Audioeffekte, für Telefone mit Wiedergabeproblemen';

  @override
  String get yourPresets => 'Deine Profile';

  @override
  String customPresetName(int number) {
    return 'Eigenes Nr. $number';
  }

  @override
  String get presetEmpty => 'Leer';

  @override
  String get presetSaveCurrent => 'Aktuelle Einstellungen hier speichern';

  @override
  String get presetApply => 'Anwenden';

  @override
  String get presetRename => 'Umbenennen';

  @override
  String get presetNameTitle => 'Name des Profils';

  @override
  String get save => 'Speichern';

  @override
  String presetApplied(String name) {
    return '„$name“ angewendet';
  }

  @override
  String presetSaved(String name) {
    return 'In „$name“ gespeichert';
  }

  @override
  String get presetDeleted => 'Profil gelöscht';

  @override
  String get presetsExportImport => 'Exportieren und importieren';

  @override
  String get presetsExport => 'In eine Datei exportieren';

  @override
  String get presetsImport => 'Datei importieren';

  @override
  String get presetsShareNote =>
      'Nichts wird auf einem Server gespeichert: Mit einer Datei bringst du deine Profile auf ein neues Gerät oder teilst sie mit der Community. Sprache, Audioquelle, Verlauf und Datenschutzeinstellungen sind nie Teil eines Profils.';

  @override
  String get presetsExported => 'Profile exportiert';

  @override
  String get presetsNothingToExport => 'Speichere zuerst ein Profil';

  @override
  String presetsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Profile importiert',
      one: '1 Profil importiert',
    );
    return '$_temp0';
  }

  @override
  String get presetsImportInvalid => 'Diese Datei ist keine Osound-Profildatei';

  @override
  String get presetsImportTitle => 'Profile importieren?';

  @override
  String presetsImportMessage(String slots) {
    return 'Die Profile der Datei ersetzen deine auf denselben Plätzen: $slots.';
  }

  @override
  String get importAction => 'Importieren';

  @override
  String get presetsFileError => 'Die Datei konnte nicht verwendet werden';

  @override
  String get repeatOff => 'Wiederholen: aus';

  @override
  String get repeatAll => 'Alle wiederholen';

  @override
  String get repeatOne => 'Titel wiederholen';

  @override
  String get backupLibrary => 'Mediathek sichern';

  @override
  String get backupLibraryDesc =>
      'Favoriten, Playlists, Verlauf und Einstellungen in einer Datei';

  @override
  String get restoreLibrary => 'Sicherung wiederherstellen';

  @override
  String get restoreLibraryDesc => 'Auf diesem oder einem neuen Gerät';

  @override
  String get backupNote =>
      'Die Datei bleibt bei dir: kein Konto, kein Server. Bewahre sie sicher auf, sie enthält deinen Hörverlauf.';

  @override
  String get backupSaved => 'Mediathek gesichert';

  @override
  String get backupFileError => 'Die Datei konnte nicht verwendet werden';

  @override
  String get backupInvalid => 'Diese Datei ist keine Osound-Sicherung';

  @override
  String get restoreTitle => 'Diese Sicherung wiederherstellen?';

  @override
  String get restoreMessage =>
      'Favoriten, Playlists und Verlauf werden zum Vorhandenen hinzugefügt; nichts wird gelöscht. Die Einstellungen aus der Datei ersetzen deine.';

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String get restoreDone => 'Sicherung wiederhergestellt';

  @override
  String get backupSettings => 'Deine Einstellungen';

  @override
  String backupFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lieblingstitel',
      one: '1 Lieblingstitel',
    );
    return '$_temp0';
  }

  @override
  String backupPlaylists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Playlists',
      one: '1 Playlist',
    );
    return '$_temp0';
  }

  @override
  String backupHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel im Verlauf',
      one: '1 Titel im Verlauf',
    );
    return '$_temp0';
  }

  @override
  String restoreFrom(String date) {
    return 'Sicherung vom $date:';
  }

  @override
  String get libraryAdd => 'Hinzufügen';

  @override
  String get sharePlaylist => 'Playlist teilen';

  @override
  String get shareAsText => 'Als Text teilen';

  @override
  String get shareAsTextHint =>
      'Die Songliste zum Einfügen in jede Messaging-App; Osound kann sie wieder öffnen';

  @override
  String get shareAsFile => 'Als Datei teilen';

  @override
  String get shareAsFileHint => 'Eine Osound-Playlistdatei (.osound.json)';

  @override
  String get savePlaylistFile => 'Als Datei speichern';

  @override
  String get playlistFileSaved => 'Playlist gespeichert';

  @override
  String get shareFailed => 'Das Teilen-Menü konnte nicht geöffnet werden';

  @override
  String shareMoreSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…und $count weitere Songs',
      one: '…und 1 weiterer Song',
    );
    return '$_temp0';
  }

  @override
  String get shareTextFooter =>
      'Zum Öffnen in Osound (kostenlos, werbefrei): Bibliothek → + → Playlist importieren → Einfügen, mit dieser ganzen Nachricht.';

  @override
  String get importPlaylist => 'Playlist importieren';

  @override
  String get importPlaylistHint =>
      'Mit dir geteilt, aus einer anderen App oder per Link';

  @override
  String get importFromFile => 'Datei öffnen';

  @override
  String get importFromFileHint =>
      'Osound-Playlist, CSV- oder JSON-Export (Spotify-, Deezer-, Apple-Music-Tools…), M3U, Apple-Music-Text oder -XML';

  @override
  String get importFromText => 'Link oder Text einfügen';

  @override
  String get importFromTextHint =>
      'Link einer öffentlichen Playlist (YouTube Music, Deezer, Spotify, Apple Music), eine geteilte Osound-Playlist oder ein Song pro Zeile';

  @override
  String get importPasteHint => 'Hier einfügen';

  @override
  String get paste => 'Einfügen';

  @override
  String get importPrivacyNote =>
      'Dateien und geteilte Osound-Playlists werden auf diesem Gerät gelesen. Ein Link wird nach deiner Bestätigung einmal beim Dienst des Links gelesen. Die Songs werden dann über die Suche gefunden, wie im Suche-Tab. Kein Konto, nichts wird anderswo gespeichert.';

  @override
  String get importLinkTitle => 'Diese Playlist lesen?';

  @override
  String importLinkMessage(String host) {
    return 'Osound öffnet einmal die öffentliche Seite dieser Playlist auf $host, um die Songliste zu lesen. $host sieht diese Anfrage wie den Besuch eines Browsers, ohne Konto.';
  }

  @override
  String get importLinkNotFound =>
      'Diese Playlist konnte nicht gelesen werden. Sie ist vielleicht privat oder gelöscht; eine Exportdatei funktioniert für jede Playlist.';

  @override
  String get importNothingFound =>
      'Keine Songs gefunden. Unterstützt: Osound-Playlists, CSV, JSON, M3U, Apple-Music-Text oder -XML und Listen mit einem Song pro Zeile.';

  @override
  String get importedPlaylistName => 'Importierte Playlist';

  @override
  String importSearchNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Songs werden über die Suche gefunden (je eine Suche).',
      one: '1 Song wird über die Suche gefunden.',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total, int found) {
    return '$done / $total · $found gefunden';
  }

  @override
  String get importStop => 'Stoppen und Gefundenes behalten';

  @override
  String get importStopping => 'Wird gestoppt…';

  @override
  String importDone(String names) {
    return 'Zu deiner Bibliothek hinzugefügt: $names';
  }

  @override
  String get importNoneFound => 'Keine Songs gefunden';

  @override
  String importResult(int found, int missing) {
    return '$found gefunden · $missing nicht gefunden';
  }

  @override
  String get importMissingTitle => 'Nicht gefunden';

  @override
  String get copyList => 'Liste kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get done => 'Fertig';

  @override
  String get onThisPhone => 'Auf diesem Gerät';

  @override
  String get onThisPhoneEmpty => 'Füge deine eigenen Musikdateien hinzu';

  @override
  String get localSongsEmpty =>
      'Musikdateien von diesem Gerät laufen hier offline, zusammen mit allem anderen: Favoriten, Playlists, Warteschlange. Wähle sie in der Dateiauswahl; Osound behält eine eigene Kopie, daher ist keine Speicherberechtigung nötig.';

  @override
  String get addLocalSongs => 'Musikdateien hinzufügen';

  @override
  String get addLocalSongsHint =>
      'Auf diesem Gerät gespeicherte Songs, offline abgespielt';

  @override
  String addingLocalSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden hinzugefügt…',
      one: '1 Datei wird hinzugefügt…',
    );
    return '$_temp0';
  }

  @override
  String localSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Songs hinzugefügt',
      one: '1 Song hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String localSongsAlreadyThere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schon vorhanden',
      one: '1 schon vorhanden',
    );
    return '$_temp0';
  }

  @override
  String localSongsUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Formate nicht unterstützt',
      one: '1 Format nicht unterstützt',
    );
    return '$_temp0';
  }

  @override
  String localSongsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count konnten nicht kopiert werden',
      one: '1 konnte nicht kopiert werden',
    );
    return '$_temp0';
  }

  @override
  String get removeLocalSong => 'Aus Osound entfernen';

  @override
  String get removeLocalSongTitle => 'Diesen Song entfernen?';

  @override
  String removeLocalSongMessage(String title) {
    return '„$title“ wird aus Osound, seinen Playlists und Favoriten entfernt. Die Originaldatei bleibt auf deinem Gerät.';
  }

  @override
  String get errorLocalFileMissing =>
      'Die Datei dieses Songs ist nicht mehr in Osound. Füge sie unter Bibliothek → Auf diesem Gerät erneut hinzu.';

  @override
  String dataLocalSongsText(String songs, String size) {
    return '$songs aus deinen eigenen Musikdateien, in Osound kopiert ($size). Offline abgespielt, nie irgendwohin gesendet. Löschen entfernt die Kopien von Osound (und diese Songs aus deinen Playlists und Favoriten), nicht deine Originaldateien.';
  }

  @override
  String get clearLocalSongsTitle => 'Songs von diesem Gerät löschen?';

  @override
  String get clearLocalSongsMessage =>
      'Die Kopien deiner Musikdateien in Osound werden gelöscht, und diese Songs verlassen deine Playlists und Favoriten. Deine Originaldateien bleiben unberührt.';

  @override
  String get localSongsCleared => 'Songs von diesem Gerät gelöscht';

  @override
  String get infinitePlay => 'Endlose Wiedergabe';

  @override
  String get infinitePlayDesc =>
      'Wenn die Warteschlange endet, spielt Osound ähnliche, noch nicht gehörte Songs weiter. Ohne Wirkung, solange Wiederholen aktiv ist.';

  @override
  String get transitions => 'Übergänge';

  @override
  String get transitionsOff => 'Aus';

  @override
  String transitionsSummary(int seconds) {
    return 'Überblendung $seconds s';
  }

  @override
  String get transitionsSmoothOnly => 'Nur sanfte Blenden';

  @override
  String get crossfade => 'Überblendung zwischen Songs';

  @override
  String get crossfadeDesc =>
      'Das Ende eines Songs geht in den nächsten über. Zwischen Songs desselben Albums aus, damit lückenlose Alben intakt bleiben.';

  @override
  String get crossfadeLength => 'Dauer der Überblendung';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get smoothControls =>
      'Sanfte Blenden bei Wiedergabe, Pause und Songwechsel';

  @override
  String get smoothControlsDesc =>
      'Der Ton wird sanft ein- und ausgeblendet statt abrupt abgeschnitten.';

  @override
  String get fadeLength => 'Dauer der Blenden';

  @override
  String millisecondsValue(int ms) {
    return '$ms ms';
  }

  @override
  String get transitionsNote =>
      'Die Überblendung spielt das Songende aus der Kopie auf dem Gerät, die Osound zu Beginn jedes Songs vollständig lädt: kein zusätzliches Netz, kein zusätzlicher Akku. Kopfhörer abziehen pausiert weiterhin sofort.';

  @override
  String get theme => 'Design';

  @override
  String get themeStyle => 'Stil';

  @override
  String get themeClassic => 'Klassisch';

  @override
  String get themeClassicDesc =>
      'Das dunkle Design von Osound. Schwarz spart Akku auf OLED-Bildschirmen.';

  @override
  String get themeColors => 'Farben';

  @override
  String get themeColorsDesc =>
      'Deine Akzent- und Hintergrundfarben, dunkel oder hell.';

  @override
  String get themeArtwork => 'Folgt dem Song';

  @override
  String get themeArtworkDesc =>
      'Die Akzentfarbe stammt vom Cover des laufenden Songs.';

  @override
  String get themeImage => 'Bild';

  @override
  String get themeImageDesc =>
      'Ein Hintergrundbild; die Farben der App werden daraus genommen.';

  @override
  String get themeAccent => 'Akzentfarbe';

  @override
  String get themeOtherColor => 'Andere Farbe';

  @override
  String get themeBackground => 'Hintergrund';

  @override
  String get themeContrastNote =>
      'Die Farben werden geprüft: Ein Akzent, der dem Hintergrund zu ähnlich ist, wird heller oder dunkler, damit Texte und Tasten lesbar bleiben.';

  @override
  String get themePicture => 'Bild';

  @override
  String get themeBlur => 'Bild weichzeichnen';

  @override
  String get themeBlurDesc =>
      'Listen sind auf einem weichgezeichneten Bild leichter zu lesen.';

  @override
  String get themePictureNote =>
      'Das Bild wird abgedunkelt bzw. aufgehellt, damit Text immer lesbar bleibt, und nur einmal gezeichnet: Designs kosten keinen zusätzlichen Akku. Dein Foto wird in den Speicher von Osound auf diesem Gerät kopiert und verlässt es nie.';

  @override
  String get themePhotoError => 'Dieses Bild kann nicht verwendet werden';

  @override
  String get pictureSakura => 'Kirschblüten';

  @override
  String get pictureStars => 'Sternennacht';

  @override
  String get pictureAurora => 'Polarlicht';

  @override
  String get pictureSunset => 'Sonnenuntergang';

  @override
  String get pictureOcean => 'Ozean';

  @override
  String get pictureMountains => 'Nebelberge';

  @override
  String get pictureYourPhoto => 'Dein Foto';

  @override
  String tooManySkips(int seconds) {
    return 'Zu viele schnelle Sprünge: Lass diesen Song mindestens $seconds s laufen';
  }

  @override
  String get closeIdleDescDesktop =>
      'Standard. Schließt du das Fenster während der Wiedergabe, läuft die Musik weiter (das Fenster wird minimiert); ohne Musik wird Osound beendet';

  @override
  String get closeWindowDescDesktop =>
      'Das Schließen des Fensters beendet Osound, auch die Musik';

  @override
  String get closeLeaveDescDesktop =>
      'Fenster minimieren oder schließen: Auch die Musik stoppt';

  @override
  String get updatesNoteDesktop =>
      'Wird beim Start der App geprüft (einmal, nicht laufend), nur im offiziellen Repository On55db-F/Osound. Auf dem Computer öffnet „Herunterladen“ die Release-Seite: Nimm die Datei für dein System und installiere sie über die aktuelle Version. Favoriten, Playlists und Einstellungen bleiben erhalten.';

  @override
  String get updateDesktopKeepsData =>
      'Installiere die neue Version über diese: Favoriten, Playlists und Einstellungen bleiben erhalten.';

  @override
  String get downloadUpdate => 'Herunterladen';

  @override
  String get protUpdatesDesktop =>
      'Nur im offiziellen Repository gesucht, über HTTPS. Auf dem Computer installiert Osound nie selbst etwas: Du lädst die neue Version von ihrer Release-Seite herunter.';

  @override
  String get protBackupDesktop =>
      'Die Daten von Osound bleiben in einem eigenen Ordner auf diesem Computer und gehen nie in eine Cloud. Um deine Bibliothek zu übertragen, nutze die Sicherungsdatei in den Einstellungen.';

  @override
  String get equalizerDesktopNote =>
      'Der Equalizer funktioniert vorerst nur auf Android: Auf dem Computer wendet der Player von Osound noch keine Audioeffekte an.';

  @override
  String get soundDoseDesktop =>
      'Am Computer: Nutze den Begrenzer oben und halte die Systemlautstärke vernünftig, denn die meisten Systeme messen nicht, wie laut deine Kopfhörer sind.';

  @override
  String get copyAsText => 'Als Text kopieren';

  @override
  String get shareTextCopied =>
      'Kopiert: Füge es in eine beliebige App oder Nachricht ein';

  @override
  String get sourcePipePipeTitle => 'PipePipe';

  @override
  String get sourcePipePipeDesc =>
      'Empfohlen. Zuerst die PipePipe-Extraktoren; öffentliche Invidious-Instanzen erst nach 2 fehlgeschlagenen Versuchen';

  @override
  String get sourcePipePipeLabel => 'PipePipe · empfohlen';

  @override
  String get sourcePipePipeInfo => 'Zuerst PipePipe, dann Invidious';

  @override
  String get sourcePipePipeInfoDesc =>
      'PipePipe findet den Ton auf diesem Gerät. Scheitert es zweimal bei einem Titel, übernimmt eine öffentliche Invidious-Instanz.';

  @override
  String get sourcePipePipeNotHere =>
      'PipePipe funktioniert vorerst nur auf Android: Auf diesem Gerät werden die öffentlichen Invidious-Instanzen verwendet.';

  @override
  String get dataServerPipePipe =>
      'PipePipe-Modus: die ID des gehörten Titels, von PipePipe auf diesem Gerät an YouTube gesendet. Nach 2 fehlgeschlagenen Versuchen geht sie stattdessen an eine öffentliche Invidious-Instanz.';
}
