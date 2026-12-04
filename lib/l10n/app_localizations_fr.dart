// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get delete => 'Supprimer';

  @override
  String get clear => 'Effacer';

  @override
  String get retry => 'Réessayer';

  @override
  String get create => 'Créer';

  @override
  String get continueAction => 'Continuer';

  @override
  String get actionView => 'Voir';

  @override
  String get actionDetails => 'Détails';

  @override
  String get actionRenew => 'Renouveler';

  @override
  String get error => 'Erreur';

  @override
  String get options => 'Options';

  @override
  String get advanced => 'Avancé';

  @override
  String get languageScreenTitle => 'Choisis ta langue';

  @override
  String get languageScreenNote =>
      'Tu pourras la changer plus tard dans les réglages.';

  @override
  String get language => 'Langue';

  @override
  String get startupFailed =>
      'Osound n\'a pas pu démarrer.\nFerme l\'application et rouvre-la.';

  @override
  String get notificationChannelName => 'Lecture audio';

  @override
  String get notificationChannelDescription => 'Contrôles de lecture Osound';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabSearch => 'Rechercher';

  @override
  String get tabLibrary => 'Bibliothèque';

  @override
  String updatedTo(String version) {
    return 'Osound a été mis à jour en version $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Osound $version est disponible';
  }

  @override
  String signatureExpiresIn(String delay) {
    return 'La signature d\'Osound expire $delay : renouvelle-la dans SideStore.';
  }

  @override
  String get signatureExpired =>
      'La signature d\'Osound a expiré : renouvelle-la dans SideStore.';

  @override
  String get delayExpired => 'expirée';

  @override
  String delayHours(String hours) {
    return 'dans $hours h';
  }

  @override
  String delayDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'dans $days jour',
    );
    return '$_temp0';
  }

  @override
  String get greetingNight => 'Bonne nuit';

  @override
  String get greetingDay => 'Bonjour';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get recommendations => 'Recommandations';

  @override
  String get recentlyPlayed => 'Écoutés récemment';

  @override
  String get homeEmpty =>
      'Lance une recherche pour commencer : tes écoutes apparaîtront ici.';

  @override
  String get searchHint => 'Titres, artistes…';

  @override
  String get searchPrompt => 'Cherche un titre ou un artiste';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get newPlaylist => 'Nouvelle playlist';

  @override
  String get likedSongs => 'Titres likés';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres',
      one: '$count titre',
    );
    return '$_temp0';
  }

  @override
  String get playlist => 'Playlist';

  @override
  String get deletePlaylistTitle => 'Supprimer la playlist ?';

  @override
  String deletePlaylistMessage(String name) {
    return '« $name » sera supprimée de cet appareil.';
  }

  @override
  String get noSongsYet => 'Aucun titre pour l\'instant';

  @override
  String get playAll => 'Tout lire';

  @override
  String get shuffle => 'Aléatoire';

  @override
  String get playlistNotFound => 'Playlist introuvable';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get playNext => 'Lire ensuite';

  @override
  String playingNext(String title) {
    return 'Lecture ensuite : $title';
  }

  @override
  String get addToQueue => 'Ajouter à la file d\'attente';

  @override
  String get addedToQueue => 'Ajouté à la file d\'attente';

  @override
  String get addToPlaylist => 'Ajouter à une playlist';

  @override
  String get removeFromThisPlaylist => 'Retirer de cette playlist';

  @override
  String get addedToPlaylist => 'Ajouté à la playlist';

  @override
  String get playlistNameHint => 'Nom de la playlist';

  @override
  String get nothingPlaying => 'Aucune lecture en cours';

  @override
  String get nowPlaying => 'EN LECTURE';

  @override
  String get queue => 'File d\'attente';

  @override
  String get queueEmpty => 'La file d\'attente est vide';

  @override
  String get play => 'Lecture';

  @override
  String get pause => 'Pause';

  @override
  String get repeat => 'Répéter';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get playbackDiagnostics => 'Diagnostic de lecture';

  @override
  String get copy => 'Copier';

  @override
  String get diagnosticsCopied => 'Diagnostic copié';

  @override
  String get diagnosticsNote =>
      'Reste sur ton appareil : rien n\'est enregistré ni envoyé. Copie-le pour signaler un problème.';

  @override
  String get diagnosticsEmpty => 'Rien pour l\'instant. Lance un titre.';

  @override
  String get loading => 'Chargement…';

  @override
  String get playbackFailed => 'Lecture impossible. Touche pour les détails.';

  @override
  String get errorNetwork =>
      'Connexion impossible. Vérifie ton réseau et réessaie.';

  @override
  String get errorServer =>
      'Le service musical ne répond pas correctement. Réessaie plus tard.';

  @override
  String errorServerCode(String code) {
    return 'Le service musical ne répond pas correctement ($code). Réessaie plus tard.';
  }

  @override
  String get errorParse =>
      'Réponse inattendue du service. Une mise à jour de l\'app est peut-être nécessaire.';

  @override
  String errorUnavailable(String detail) {
    return 'Ce titre n\'est pas disponible à la lecture ($detail).';
  }

  @override
  String get errorNoServer =>
      'Aucun serveur de lecture ne répond en ce moment : YouTube bloque les serveurs publics. Réessaie dans quelques minutes, ou indique ton propre serveur Invidious dans Réglages (Source audio).';

  @override
  String get errorUnexpected => 'Une erreur inattendue est survenue.';

  @override
  String playerError(String title, String message) {
    return '« $title » : $message';
  }

  @override
  String get installCancelled => 'Installation annulée.';

  @override
  String get installConflict =>
      'Android a refusé la mise à jour : la version installée n\'est pas signée avec la clé officielle. Installe cette version à la main depuis GitHub (une dernière désinstallation sera nécessaire).';

  @override
  String get installStorage => 'Espace de stockage insuffisant.';

  @override
  String get installFailed => 'L\'installation a échoué.';

  @override
  String downloadFailed(String detail) {
    return 'Téléchargement impossible ($detail)';
  }

  @override
  String unexpectedErrorDetail(String detail) {
    return 'Erreur inattendue : $detail';
  }

  @override
  String installedVersion(String version) {
    return 'Version installée : $version';
  }

  @override
  String get whatsNew => 'Nouveautés';

  @override
  String get noReleaseNotes => 'Pas de notes pour cette version.';

  @override
  String get updateKeepsData =>
      'Tes favoris, playlists, historique et réglages sont conservés.';

  @override
  String get updateSideStoreKeepsData =>
      'SideStore va s\'ouvrir et installer la nouvelle version par-dessus l\'app actuelle. Tes favoris, playlists, historique et réglages sont conservés.';

  @override
  String downloadingPercent(String percent) {
    return 'Téléchargement… $percent %';
  }

  @override
  String get verifyingUpdate => 'Vérification du fichier et de sa signature…';

  @override
  String get installingUpdate =>
      'Android va te demander de confirmer la mise à jour. L\'application se fermera pendant l\'installation : rouvre-la ensuite.';

  @override
  String get needsInstallPermission =>
      'Pour installer la mise à jour, autorise Osound à installer des applications (« Sources inconnues »), puis reviens ici et appuie sur « Installer ».';

  @override
  String get later => 'Plus tard';

  @override
  String get skipThisVersion => 'Ignorer cette version';

  @override
  String get allow => 'Autoriser';

  @override
  String get install => 'Installer';

  @override
  String get viewOnGitHub => 'Voir sur GitHub';

  @override
  String get updateAction => 'Mettre à jour';

  @override
  String get updateErrorVersion => 'Version de l\'application illisible';

  @override
  String get updateErrorNoFile =>
      'Aucun fichier compatible avec cet appareil dans cette version';

  @override
  String updateErrorDownload(String detail) {
    return 'Téléchargement interrompu ($detail)';
  }

  @override
  String updateErrorInstall(String detail) {
    return 'Installation impossible ($detail)';
  }

  @override
  String get verifyMissing => 'Fichier téléchargé introuvable';

  @override
  String get verifyCorrupt =>
      'Le fichier téléchargé est corrompu (empreinte SHA-256 différente)';

  @override
  String get verifyNotAnApp =>
      'Ce fichier n\'est pas une application Android valide';

  @override
  String verifyNotOsound(String name) {
    return 'Ce fichier n\'est pas Osound ($name)';
  }

  @override
  String verifyWrongVersion(String version) {
    return 'Version inattendue dans le fichier ($version)';
  }

  @override
  String get verifyUnreadableSignature =>
      'Impossible de lire la signature de l\'application';

  @override
  String get verifySignatureMismatch =>
      'Signature différente de l\'application installée : mise à jour refusée';

  @override
  String get updatesTitle => 'Mises à jour';

  @override
  String get channelAllShort => 'Toutes les versions';

  @override
  String get channelMinorShort => 'Nouvelles fonctions seulement';

  @override
  String get channelMajorShort => 'Grandes versions seulement';

  @override
  String get channelManualShort => 'Manuel (aucune vérification automatique)';

  @override
  String get channelAll => 'Toutes';

  @override
  String get channelMinor => 'Mineures';

  @override
  String get channelMajor => 'Majeures';

  @override
  String get channelManual => 'Manuel';

  @override
  String get channelAllDesc =>
      'Chaque nouvelle version, petits correctifs compris (par défaut)';

  @override
  String get channelMinorDesc =>
      'Les nouvelles fonctions (0.6.0, 1.0.0…), sans les petits correctifs (0.6.1)';

  @override
  String get channelMajorDesc =>
      'Seulement les grandes versions (1.0.0, 2.0.0…)';

  @override
  String get channelManualDesc =>
      'Aucune vérification automatique : le bouton ouvre la page des versions sur GitHub';

  @override
  String get upToDate => 'Osound est à jour';

  @override
  String get checkFailed => 'Vérification impossible pour le moment';

  @override
  String get skippedForgotten => 'Cette version sera de nouveau proposée';

  @override
  String get updatesNoteIos =>
      'Vérifiées au démarrage de l\'app (une fois, pas en continu), uniquement depuis le dépôt officiel On55db-F/Osound. Sur iPhone, « Mettre à jour » passe la nouvelle version à SideStore, qui l\'installe par-dessus l\'app actuelle en gardant tes données.';

  @override
  String get updatesNoteAndroid =>
      'Vérifiées au démarrage de l\'app (une fois, pas en continu), uniquement depuis le dépôt officiel On55db-F/Osound. Avant l\'installation, le fichier est contrôlé : empreinte SHA-256, nom du paquet, version et même clé de signature que l\'app installée. Tes favoris, playlists et réglages sont conservés.';

  @override
  String get openReleasesOnGitHub => 'Ouvrir les versions sur GitHub';

  @override
  String get checkForUpdate => 'Rechercher une mise à jour';

  @override
  String signatureValidUntil(String date, String delay) {
    return 'Signature valable jusqu\'au $date ($delay)';
  }

  @override
  String get signatureRenewHint =>
      'SideStore la renouvelle tout seul avant la fin (LocalDevVPN connecté). Touche pour ouvrir SideStore et la renouveler.';

  @override
  String get addSideStoreSource => 'Ajouter la source Osound à SideStore';

  @override
  String get addSideStoreSourceDesc =>
      'SideStore affichera Osound et ses mises à jour, et renouvelle la signature de l\'app tous les 7 jours.';

  @override
  String get unskipVersion => 'Ne plus ignorer la version ignorée';

  @override
  String unskipVersionDesc(String version) {
    return 'Version $version : elle sera de nouveau proposée';
  }

  @override
  String get audioSource => 'Source audio';

  @override
  String get sourceAutoLabel => 'Automatique classique';

  @override
  String get sourceManualUnset => 'Mon serveur (pas encore choisi)';

  @override
  String sourceManualHost(String host) {
    return 'Mon serveur : $host';
  }

  @override
  String get sourceOffLabel => 'YouTube directement';

  @override
  String get serverAddressRefused =>
      'Adresse refusée. Elle doit commencer par https:// (http:// seulement pour un serveur de ton réseau local), sans identifiant ni mot de passe. Exemple : https://invidious.exemple.org';

  @override
  String serverSaved(String name) {
    return 'Serveur enregistré : $name';
  }

  @override
  String serverNotRecognized(String detail) {
    return 'Serveur non reconnu : $detail';
  }

  @override
  String get instancesFetchFailed =>
      'Impossible de récupérer la liste pour le moment';

  @override
  String instancesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances disponibles',
      one: '$count instance disponible',
    );
    return '$_temp0';
  }

  @override
  String get audioSourceNote =>
      'La recherche et les pochettes viennent de YouTube Music. Le son est trouvé par PipePipe sur Android, ou passe par un serveur Invidious, un projet libre qui gère les protections de YouTube de son côté. La qualité audio est la même dans tous les cas.';

  @override
  String get sourceAutoTitle => 'Automatique classique';

  @override
  String get sourceAutoDesc =>
      'Secondaire. Instances publiques Invidious, choisies dans leur liste officielle';

  @override
  String get sourceManualTitle => 'Mon serveur';

  @override
  String get sourceManualDesc =>
      'Une instance Invidious que tu choisis (par exemple la tienne)';

  @override
  String get sourceOffTitle => 'Désactivé';

  @override
  String get sourceOffDesc => 'YouTube directement, sans serveur intermédiaire';

  @override
  String get instancesNotFetched => 'Liste pas encore récupérée';

  @override
  String instancesKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances connues',
      one: '$count instance connue',
    );
    return '$_temp0';
  }

  @override
  String get instancesAutoUpdated =>
      'La liste est mise à jour automatiquement chaque jour';

  @override
  String lastInstance(String host) {
    return 'Dernière instance utilisée : $host';
  }

  @override
  String get refreshList => 'Actualiser la liste';

  @override
  String get serverAddress => 'Adresse du serveur';

  @override
  String get serverAddressHint => 'https://invidious.exemple.org';

  @override
  String get serverAddressHelper => 'L\'adresse de ton instance Invidious';

  @override
  String get testAndSave => 'Tester et enregistrer';

  @override
  String get audioSourcePrivacy =>
      'Vie privée : le serveur choisi voit quels titres tu écoutes et ton adresse IP, comme YouTube. Osound ne lui envoie rien d\'autre.';

  @override
  String get decimalSeparator => ',';

  @override
  String sizeBytes(String value) {
    return '$value o';
  }

  @override
  String sizeKB(String value) {
    return '$value Ko';
  }

  @override
  String sizeMB(String value) {
    return '$value Mo';
  }

  @override
  String sizeGB(String value) {
    return '$value Go';
  }

  @override
  String get historySize => 'Taille de l\'historique';

  @override
  String get clearHistoryTitle => 'Effacer l\'historique ?';

  @override
  String get clearHistoryMessage =>
      'La liste des titres récemment écoutés sera supprimée.';

  @override
  String get historyCleared => 'Historique effacé';

  @override
  String get clearAudioCacheTitle => 'Vider le cache audio ?';

  @override
  String get clearAudioCacheMessage =>
      'Les titres déjà téléchargés le seront de nouveau à la prochaine écoute (le titre en cours est gardé).';

  @override
  String get emptyAction => 'Vider';

  @override
  String bytesFreed(String size) {
    return '$size libérés';
  }

  @override
  String get maxAudioCacheSize => 'Taille maximale du cache audio';

  @override
  String cacheLimitChoice(String size, String count) {
    return '$size (environ $count titres)';
  }

  @override
  String get resetSettingsTitle => 'Réinitialiser les réglages ?';

  @override
  String get resetSettingsMessage =>
      'Tous les réglages reprennent leur valeur par défaut. Ta bibliothèque, ton historique, le cache et la langue sont gardés.';

  @override
  String get resetAction => 'Réinitialiser';

  @override
  String get settingsWereReset => 'Réglages réinitialisés';

  @override
  String get sectionPlayback => 'Lecture';

  @override
  String get prefetchNext => 'Précharger le titre suivant';

  @override
  String get prefetchNextDesc =>
      'Le début du titre suivant est téléchargé en même temps que le titre en cours : il démarre sans attendre, sans réveiller la radio une fois de plus.';

  @override
  String get listeningHistory => 'Historique d\'écoute';

  @override
  String get listeningHistoryDesc =>
      'Garde les titres écoutés pour « Récemment écoutés » et les recommandations. Il reste sur ton appareil.';

  @override
  String get clearHistory => 'Effacer l\'historique';

  @override
  String get sectionStorage => 'Stockage';

  @override
  String get audioCache => 'Cache audio';

  @override
  String audioCacheUsage(String used, String limit) {
    return '$used utilisés sur $limit. Les titres écoutés en entier se rejouent sans réseau.';
  }

  @override
  String get maxCacheSize => 'Taille maximale du cache';

  @override
  String maxCacheSizeDesc(String size) {
    return '$size. Plus grand = plus de titres rejoués sans réseau (moins de batterie et de données).';
  }

  @override
  String get sectionPrivacy => 'Confidentialité et sécurité';

  @override
  String get yourData => 'Vos données';

  @override
  String get yourDataDesc =>
      'Ce qu\'Osound stocke, où, et ce qui sort (ou pas)';

  @override
  String get security => 'Sécurité';

  @override
  String get securityDescOn => 'Écran privé activé, protections actives';

  @override
  String get securityDescOff =>
      'Écran privé, session YouTube, protections actives';

  @override
  String get sectionGeneral => 'Général';

  @override
  String get reduceAnimations => 'Réduire les animations';

  @override
  String get reduceAnimationsDesc =>
      'Les écrans changent sans animation. Le réglage « Supprimer les animations » du téléphone fait la même chose.';

  @override
  String get advancedMode => 'Mode avancé';

  @override
  String get advancedModeDesc =>
      'Affiche tous les réglages, pour un contrôle complet';

  @override
  String get resetSettings => 'Réinitialiser les réglages';

  @override
  String get resetSettingsDesc =>
      'Valeurs par défaut, sans toucher à ta bibliothèque';

  @override
  String get privateScreen => 'Écran privé';

  @override
  String get privateScreenDescIos =>
      'Masque le contenu d\'Osound dans le sélecteur d\'applis. iOS ne permet pas de bloquer les captures d\'écran. Ne change rien à la lecture.';

  @override
  String get privateScreenDescAndroid =>
      'Masque Osound dans les applis récentes et bloque les captures d\'écran. Ne change rien à la lecture.';

  @override
  String get rememberSession => 'Mémoriser la session YouTube';

  @override
  String get rememberSessionDesc =>
      'Garde l\'identifiant de visiteur anonyme que YouTube donne à chaque appli (7 jours max). Désactivé : il est effacé et un nouveau est demandé à chaque démarrage (première recherche un peu plus lente).';

  @override
  String get alwaysOnProtections => 'Protections toujours actives';

  @override
  String get protEncryptedTitle => 'Connexions chiffrées';

  @override
  String get protEncrypted =>
      'Tout le trafic Internet passe en HTTPS. Le HTTP non chiffré n\'est accepté que pour un serveur de ton réseau local.';

  @override
  String get protUpdatesTitle => 'Mises à jour vérifiées';

  @override
  String get protUpdatesIos =>
      'Proposées uniquement depuis le dépôt officiel, et installées par SideStore avec ta confirmation.';

  @override
  String get protUpdatesAndroid =>
      'Uniquement depuis le dépôt officiel, avec contrôle de l\'empreinte SHA-256 et de la clé de signature. Android demande toujours ta confirmation.';

  @override
  String get protBackupTitle => 'Aucune sauvegarde cloud';

  @override
  String get protBackupIos =>
      'Les données d\'Osound sont exclues des sauvegardes iCloud et ordinateur.';

  @override
  String get protBackupAndroid =>
      'Les données d\'Osound ne sont ni sauvegardées dans le cloud ni copiées vers un nouveau téléphone par Android.';

  @override
  String get protTrackersTitle => 'Aucun traceur';

  @override
  String get protTrackers =>
      'Pas d\'identifiant publicitaire, pas de statistiques, pas de compte. Permissions réduites au strict nécessaire.';

  @override
  String get protSettingsTitle => 'Réglages contrôlés';

  @override
  String get protSettings =>
      'Une valeur inconnue ou abîmée est remplacée par sa valeur par défaut. L\'adresse d\'un serveur est vérifiée (pas d\'identifiant ni de mot de passe dedans).';

  @override
  String get protLogTitle => 'Journal de diagnostic discret';

  @override
  String get protLog =>
      'Il reste sur l\'appareil et ne garde que le nom des serveurs, jamais les adresses complètes ni les jetons.';

  @override
  String get yourDataIntro =>
      'Osound n\'a ni compte, ni publicité, ni statistiques. Rien n\'est envoyé à On55db ni à personne d\'autre que les serveurs listés plus bas, et seulement ce qu\'il faut pour la musique.';

  @override
  String get storedOnPhone => 'Ce qui est stocké sur ton appareil';

  @override
  String get storedOnPhoneNote =>
      'Tout est dans l\'espace privé de l\'app : les autres applis n\'y ont pas accès, rien n\'est sauvegardé dans le cloud, et tout disparaît si tu désinstalles Osound.';

  @override
  String favoriteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoris',
      one: '$count favori',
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
    return '$favorites, $playlists. Stockage privé de l\'app.';
  }

  @override
  String get clearLibraryTitle => 'Effacer la bibliothèque ?';

  @override
  String get clearLibraryMessage =>
      'Tes favoris, playlists et ton historique seront supprimés définitivement.';

  @override
  String get libraryCleared => 'Bibliothèque effacée';

  @override
  String dataHistoryText(String songs, String max, String detail) {
    return '$songs ($max au maximum). $detail';
  }

  @override
  String get historyUsedFor =>
      'Sert à « Récemment écoutés » et aux recommandations.';

  @override
  String get historyOff => 'Enregistrement désactivé.';

  @override
  String dataAudioCacheText(String used, String limit) {
    return '$used sur $limit. Les titres écoutés, pour les rejouer sans réseau. Dossier cache : le système peut le vider s\'il manque de place. Le volume mesuré de chaque titre écouté est gardé aussi (quelques octets, pour la normalisation du volume).';
  }

  @override
  String get audioCacheEmptied => 'Cache audio vidé';

  @override
  String get artwork => 'Pochettes';

  @override
  String dataArtworkText(String size) {
    return '$size. Images des titres, gardées 60 jours. Dossier cache.';
  }

  @override
  String get clearArtworkTitle => 'Vider le cache des pochettes ?';

  @override
  String get clearArtworkMessage =>
      'Les images seront téléchargées de nouveau quand elles s\'afficheront.';

  @override
  String get artworkCleared => 'Pochettes effacées';

  @override
  String get streamAddresses => 'Adresses des flux audio';

  @override
  String addressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adresses',
      one: '$count adresse',
    );
    return '$_temp0';
  }

  @override
  String dataStreamsText(String count) {
    return '$count. Pour relancer un titre récent sans nouvelle recherche. Elles expirent d\'elles-mêmes après quelques heures.';
  }

  @override
  String get clearStreamsTitle => 'Effacer les adresses des flux ?';

  @override
  String get clearStreamsMessage =>
      'Les prochains titres seront cherchés de nouveau.';

  @override
  String get streamsCleared => 'Adresses effacées';

  @override
  String get youtubeSession => 'Session YouTube';

  @override
  String get sessionPresent => 'Présente';

  @override
  String get sessionNone => 'Aucune';

  @override
  String dataSessionText(String state) {
    return '$state. Identifiant de visiteur anonyme que YouTube donne à chaque appli, gardé 7 jours au maximum. Aucun compte.';
  }

  @override
  String get forgetSessionTitle => 'Oublier la session YouTube ?';

  @override
  String get forgetSessionMessage =>
      'Une nouvelle session anonyme sera demandée à la prochaine recherche.';

  @override
  String get sessionForgotten => 'Session oubliée';

  @override
  String get diagnosticsLog => 'Journal de diagnostic';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '$count ligne',
    );
    return '$_temp0';
  }

  @override
  String dataLogText(String lines) {
    return '$lines. Étapes de chargement des titres, pour comprendre un problème (bouton 🐞). Noms des serveurs seulement, sans adresse complète. Il ne quitte l\'appareil que si tu le copies toi-même.';
  }

  @override
  String get clearLogTitle => 'Effacer le journal ?';

  @override
  String get clearLogMessage => 'Le journal de diagnostic sera vidé.';

  @override
  String get logCleared => 'Journal effacé';

  @override
  String get dataSettingsText =>
      'Tes choix dans les réglages, dont la langue. Stockage privé de l\'app. Pour les remettre à zéro : mode avancé, « Réinitialiser les réglages » (la langue est gardée).';

  @override
  String get downloadedUpdate => 'Mise à jour téléchargée';

  @override
  String get dataUpdateText =>
      'Le fichier d\'une nouvelle version, le temps de l\'installer. Supprimé dès qu\'Android l\'a copié, et au démarrage suivant au plus tard.';

  @override
  String get leavesPhone => 'Ce qui sort de l\'appareil';

  @override
  String get leavesPhoneNote =>
      'Comme pour toute connexion, chacun de ces serveurs voit ton adresse IP. Tout passe en HTTPS.';

  @override
  String get youtubeServers => 'YouTube et YouTube Music';

  @override
  String get dataYoutubeText =>
      'Tes recherches, l\'identifiant des titres écoutés (pour les infos, les suggestions et le son) et la session anonyme. Quand le son ne passe pas par un serveur Invidious, il vient directement de YouTube (googlevideo.com), PipePipe compris. Jamais ta bibliothèque ni ton historique.';

  @override
  String get streamServerTitle => 'Source audio';

  @override
  String get dataServerAuto =>
      'Mode Automatique classique : l\'identifiant du titre écouté, envoyé à une instance publique Invidious. La liste des instances vient de api.invidious.io (une fois par jour au plus).';

  @override
  String dataServerManual(String host) {
    return 'Mode Mon serveur : l\'identifiant du titre écouté, envoyé à $host.';
  }

  @override
  String get yourServer => 'ton serveur';

  @override
  String get dataServerOff =>
      'Désactivé : aucun serveur intermédiaire n\'est contacté.';

  @override
  String get imageServers => 'Serveurs d\'images de YouTube';

  @override
  String get dataImagesText =>
      'L\'adresse de chaque pochette affichée (i.ytimg.com, lh3.googleusercontent.com), une seule fois grâce au cache.';

  @override
  String get dataGithubManual =>
      'Mises à jour en mode Manuel : contacté seulement quand tu ouvres la page des versions.';

  @override
  String get dataGithubAuto =>
      'Une demande de la liste des versions d\'Osound au démarrage, puis le téléchargement si tu installes une mise à jour. Aucun identifiant envoyé.';

  @override
  String get neverLeaves => 'Ce qui ne sort jamais';

  @override
  String get neverLeavesNote =>
      'Ta bibliothèque, ton historique, tes réglages et le journal de diagnostic restent sur l\'appareil. Pas de sauvegarde cloud, pas de transfert vers un nouvel appareil, pas de statistiques d\'usage, pas de rapport de plantage envoyé.';

  @override
  String get clearEverything => 'Tout effacer';

  @override
  String get clearEverythingTitle => 'Tout effacer ?';

  @override
  String get clearEverythingMessage =>
      'Bibliothèque, historique, caches, adresses des flux, session YouTube et journal seront supprimés. Tes réglages sont gardés.';

  @override
  String get everythingCleared => 'Toutes les données ont été effacées';

  @override
  String get sectionSound => 'Son';

  @override
  String get sectionBattery => 'Batterie';

  @override
  String get audioQuality => 'Qualité audio';

  @override
  String get qualityAuto => 'Automatique';

  @override
  String get qualityMax => 'Max';

  @override
  String get qualityHigh => 'Haute';

  @override
  String get qualityMedium => 'Moyenne';

  @override
  String get qualityLow => 'Basse';

  @override
  String get qualityAutoDesc =>
      'Suit la vitesse de connexion mesurée (de Basse à Haute)';

  @override
  String get qualityMaxDesc =>
      'Meilleur flux disponible (Opus 160 kbit/s sur Android)';

  @override
  String get qualityHighDesc =>
      'AAC 128 kbit/s, décodé par la puce du téléphone';

  @override
  String get qualityMediumDesc => 'Environ 70 kbit/s';

  @override
  String get qualityLowDesc =>
      'Environ 50 kbit/s, le plus petit téléchargement';

  @override
  String get qualityNote =>
      'Les titres déjà enregistrés sur l\'appareil se rejouent dans la qualité où ils ont été enregistrés.';

  @override
  String get volumeNormalization => 'Normalisation du volume';

  @override
  String get volumeNormalizationDesc =>
      'Tous les titres au même volume, pas de saut entre un titre calme et un titre fort';

  @override
  String get equalizer => 'Égaliseur';

  @override
  String get equalizerOff => 'Désactivé';

  @override
  String equalizerOnPreset(String preset) {
    return 'Activé · $preset';
  }

  @override
  String get equalizerUnsupported => 'Android uniquement pour l\'instant';

  @override
  String get useEqualizer => 'Utiliser l\'égaliseur';

  @override
  String get equalizerPresets => 'Préréglages';

  @override
  String get equalizerBands => 'Bandes';

  @override
  String get equalizerResetFlat => 'Remettre à plat';

  @override
  String get equalizerNote =>
      'Appliqué sur le téléphone par les effets audio d\'Android, à Osound seulement. Les bandes dépendent de ton téléphone.';

  @override
  String get equalizerIosNote =>
      'L\'égaliseur ne fonctionne que sur Android pour l\'instant : sur iPhone, le lecteur du système qu\'utilise Osound n\'accepte pas d\'effets audio.';

  @override
  String get equalizerRestartNote =>
      'Redémarre Osound pour activer les effets audio (ils étaient désactivés au lancement).';

  @override
  String get eqPresetFlat => 'Plat';

  @override
  String get eqPresetBassBoost => 'Basses renforcées';

  @override
  String get eqPresetTrebleBoost => 'Aigus renforcés';

  @override
  String get eqPresetVocal => 'Voix';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetElectronic => 'Électro';

  @override
  String get eqPresetClassical => 'Classique';

  @override
  String get eqPresetAcoustic => 'Acoustique';

  @override
  String get eqPresetCustom => 'Personnalisé';

  @override
  String get volumeLimiter => 'Limiteur de volume';

  @override
  String get limiterOff => 'Désactivé';

  @override
  String limiterValue(String db) {
    return 'Max $db dBFS';
  }

  @override
  String get limiterLevel => 'Niveau de sortie maximal';

  @override
  String get limiterNone => 'Aucune limite';

  @override
  String limiterChoice(String db) {
    return '$db dBFS';
  }

  @override
  String get limiterExplain =>
      'Osound garde sa propre sortie numérique à ce niveau ou en dessous, pareil sur chaque appareil, casque ou enceinte. 0 dBFS est le plus fort possible pour un signal numérique ; chaque −6 dB le divise par deux.';

  @override
  String get limiterHonest =>
      'Ce qu\'il ne peut pas faire : une app ne peut pas mesurer le volume réel dans tes oreilles (dB SPL). Il dépend de ton casque et du volume du système, et demande du matériel calibré (comme les Pixel Buds ou la fonction « dose sonore » de certains téléphones).';

  @override
  String get hearingProtection => 'Protection de l\'audition (système)';

  @override
  String get soundDoseAndroid =>
      'Sur les téléphones compatibles, Android te prévient quand l\'écoute a été trop forte trop longtemps (dose sonore) et peut baisser le volume. La lecture d\'Osound est comptée comme celle de toute app de musique.';

  @override
  String get soundDoseIos =>
      'Sur iPhone : Réglages → Sons et vibrations → Sécurité des écouteurs, pour réduire les sons forts et recevoir les notifications. La lecture d\'Osound est comptée comme celle de toute app de musique.';

  @override
  String get openSoundSettings => 'Ouvrir les réglages du son';

  @override
  String get closeBehavior => 'En arrière-plan';

  @override
  String get closeIdle => 'S\'arrêter après 5 min sans lecture';

  @override
  String get closeIdleDesc => 'Par défaut. La musique continue en arrière-plan';

  @override
  String get closeWindow => 'S\'arrêter quand sa fenêtre est fermée';

  @override
  String get closeWindowDesc =>
      'Balayée des apps récentes : tout s\'arrête, la musique aussi';

  @override
  String get closeLeave => 'S\'arrêter dès qu\'elle quitte l\'écran';

  @override
  String get closeLeaveDesc =>
      'Bouton d\'accueil, autre app ou écran éteint : la musique s\'arrête aussi';

  @override
  String get settingsPresets => 'Préréglages des réglages';

  @override
  String get settingsPresetsDesc =>
      'Économie de batterie, performance, compatibilité, les tiens';

  @override
  String get readyPresets => 'Préréglages prêts à l\'emploi';

  @override
  String get presetBattery => 'Économie de batterie';

  @override
  String get presetBatteryDesc =>
      'Qualité moyenne, sans égaliseur, moins d\'animations, cache plus grand';

  @override
  String get presetPerformance => 'Performance';

  @override
  String get presetPerformanceDesc =>
      'Qualité max, plus grand cache, app gardée prête en arrière-plan';

  @override
  String get presetCompatibility => 'Compatibilité';

  @override
  String get presetCompatibilityDesc =>
      'AAC 128 kbit/s et aucun effet audio, pour les téléphones où la lecture a des soucis';

  @override
  String get yourPresets => 'Tes préréglages';

  @override
  String customPresetName(int number) {
    return 'Personnalisé n°$number';
  }

  @override
  String get presetEmpty => 'Vide';

  @override
  String get presetSaveCurrent => 'Enregistrer les réglages actuels ici';

  @override
  String get presetApply => 'Appliquer';

  @override
  String get presetRename => 'Renommer';

  @override
  String get presetNameTitle => 'Nom du préréglage';

  @override
  String get save => 'Enregistrer';

  @override
  String presetApplied(String name) {
    return '« $name » appliqué';
  }

  @override
  String presetSaved(String name) {
    return 'Enregistré dans « $name »';
  }

  @override
  String get presetDeleted => 'Préréglage supprimé';

  @override
  String get presetsExportImport => 'Exporter et importer';

  @override
  String get presetsExport => 'Exporter dans un fichier';

  @override
  String get presetsImport => 'Importer un fichier';

  @override
  String get presetsShareNote =>
      'Rien n\'est stocké sur un serveur : un fichier permet de passer tes préréglages sur un nouvel appareil ou de les partager avec la communauté. La langue, la source audio, l\'historique et les réglages de confidentialité ne font jamais partie d\'un préréglage.';

  @override
  String get presetsExported => 'Préréglages exportés';

  @override
  String get presetsNothingToExport => 'Enregistre d\'abord un préréglage';

  @override
  String presetsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count préréglages importés',
      one: '1 préréglage importé',
    );
    return '$_temp0';
  }

  @override
  String get presetsImportInvalid =>
      'Ce fichier n\'est pas un fichier de préréglages Osound';

  @override
  String get presetsImportTitle => 'Importer les préréglages ?';

  @override
  String presetsImportMessage(String slots) {
    return 'Les préréglages du fichier remplacent les tiens aux mêmes emplacements : $slots.';
  }

  @override
  String get importAction => 'Importer';

  @override
  String get presetsFileError => 'Impossible d\'utiliser le fichier';

  @override
  String get repeatOff => 'Répéter : désactivé';

  @override
  String get repeatAll => 'Tout répéter';

  @override
  String get repeatOne => 'Répéter le titre';

  @override
  String get backupLibrary => 'Sauvegarder la bibliothèque';

  @override
  String get backupLibraryDesc =>
      'Favoris, playlists, historique et réglages dans un fichier';

  @override
  String get restoreLibrary => 'Restaurer une sauvegarde';

  @override
  String get restoreLibraryDesc => 'Sur cet appareil ou un nouveau';

  @override
  String get backupNote =>
      'Le fichier reste chez toi : pas de compte, pas de serveur. Garde-le en lieu sûr, il contient ton historique d\'écoute.';

  @override
  String get backupSaved => 'Bibliothèque sauvegardée';

  @override
  String get backupFileError => 'Impossible d\'utiliser le fichier';

  @override
  String get backupInvalid => 'Ce fichier n\'est pas une sauvegarde Osound';

  @override
  String get restoreTitle => 'Restaurer cette sauvegarde ?';

  @override
  String get restoreMessage =>
      'Les favoris, playlists et l\'historique s\'ajoutent à ce qui est déjà là ; rien n\'est supprimé. Les réglages du fichier remplacent les tiens.';

  @override
  String get restoreAction => 'Restaurer';

  @override
  String get restoreDone => 'Sauvegarde restaurée';

  @override
  String get backupSettings => 'Tes réglages';

  @override
  String backupFavorites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres likés',
      one: '1 titre liké',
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
      other: '$count titres dans l\'historique',
      one: '1 titre dans l\'historique',
    );
    return '$_temp0';
  }

  @override
  String restoreFrom(String date) {
    return 'Sauvegarde du $date :';
  }

  @override
  String get libraryAdd => 'Ajouter';

  @override
  String get sharePlaylist => 'Partager la playlist';

  @override
  String get shareAsText => 'Partager en texte';

  @override
  String get shareAsTextHint =>
      'La liste des titres, à coller dans n\'importe quelle messagerie ; Osound sait la rouvrir';

  @override
  String get shareAsFile => 'Partager en fichier';

  @override
  String get shareAsFileHint => 'Un fichier de playlist Osound (.osound.json)';

  @override
  String get savePlaylistFile => 'Enregistrer dans un fichier';

  @override
  String get playlistFileSaved => 'Playlist enregistrée';

  @override
  String get shareFailed => 'Impossible d\'ouvrir le menu de partage';

  @override
  String shareMoreSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…et $count autres titres',
      one: '…et 1 autre titre',
    );
    return '$_temp0';
  }

  @override
  String get shareTextFooter =>
      'Pour l\'ouvrir dans Osound (gratuit, sans pub) : Bibliothèque → + → Importer une playlist → Coller, avec tout ce message.';

  @override
  String get importPlaylist => 'Importer une playlist';

  @override
  String get importPlaylistHint =>
      'Partagée avec vous, d\'une autre appli ou depuis un lien';

  @override
  String get importFromFile => 'Ouvrir un fichier';

  @override
  String get importFromFileHint =>
      'Playlist Osound, export CSV ou JSON (outils Spotify, Deezer, Apple Music…), M3U, texte ou XML d\'Apple Music';

  @override
  String get importFromText => 'Coller un lien ou du texte';

  @override
  String get importFromTextHint =>
      'Lien de playlist publique (YouTube Music, Deezer, Spotify, Apple Music), playlist Osound partagée, ou un titre par ligne';

  @override
  String get importPasteHint => 'Collez ici';

  @override
  String get paste => 'Coller';

  @override
  String get importPrivacyNote =>
      'Les fichiers et les playlists Osound partagées sont lus sur cet appareil. Un lien est lu une seule fois, auprès du service du lien, après votre accord. Les titres sont ensuite retrouvés avec la recherche, comme dans l\'onglet Recherche. Aucun compte, rien n\'est gardé ailleurs.';

  @override
  String get importLinkTitle => 'Lire cette playlist ?';

  @override
  String importLinkMessage(String host) {
    return 'Osound va ouvrir une fois la page publique de cette playlist sur $host pour lire la liste des titres. $host voit cette demande comme la visite d\'un navigateur, sans aucun compte.';
  }

  @override
  String get importLinkNotFound =>
      'Impossible de lire cette playlist. Elle est peut-être privée ou supprimée ; un fichier d\'export fonctionne pour n\'importe quelle playlist.';

  @override
  String get importNothingFound =>
      'Aucun titre trouvé. Pris en charge : playlists Osound, CSV, JSON, M3U, texte ou XML d\'Apple Music et listes avec un titre par ligne.';

  @override
  String get importedPlaylistName => 'Playlist importée';

  @override
  String importSearchNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count titres seront retrouvés avec la recherche (une recherche chacun).',
      one: '1 titre sera retrouvé avec la recherche.',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total, int found) {
    return '$done / $total · $found trouvés';
  }

  @override
  String get importStop => 'Arrêter et garder ce qui est trouvé';

  @override
  String get importStopping => 'Arrêt…';

  @override
  String importDone(String names) {
    return 'Ajoutée à votre bibliothèque : $names';
  }

  @override
  String get importNoneFound => 'Aucun titre n\'a pu être retrouvé';

  @override
  String importResult(int found, int missing) {
    return '$found trouvés · $missing introuvables';
  }

  @override
  String get importMissingTitle => 'Introuvables';

  @override
  String get copyList => 'Copier la liste';

  @override
  String get copied => 'Copié';

  @override
  String get done => 'Terminé';

  @override
  String get onThisPhone => 'Sur cet appareil';

  @override
  String get onThisPhoneEmpty => 'Ajoutez vos propres fichiers audio';

  @override
  String get localSongsEmpty =>
      'Les fichiers audio de cet appareil se lisent ici, hors ligne, avec tout le reste : favoris, playlists, file d\'attente. Choisissez-les dans le sélecteur de fichiers ; Osound garde sa propre copie, aucune autorisation de stockage n\'est nécessaire.';

  @override
  String get addLocalSongs => 'Ajouter des fichiers audio';

  @override
  String get addLocalSongsHint =>
      'Titres enregistrés sur cet appareil, lus hors ligne';

  @override
  String addingLocalSongs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajout de $count fichiers…',
      one: 'Ajout d\'1 fichier…',
    );
    return '$_temp0';
  }

  @override
  String localSongsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres ajoutés',
      one: '1 titre ajouté',
    );
    return '$_temp0';
  }

  @override
  String localSongsAlreadyThere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà présents',
      one: '1 déjà présent',
    );
    return '$_temp0';
  }

  @override
  String localSongsUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count formats non pris en charge',
      one: '1 format non pris en charge',
    );
    return '$_temp0';
  }

  @override
  String localSongsFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count n\'ont pas pu être copiés',
      one: '1 n\'a pas pu être copié',
    );
    return '$_temp0';
  }

  @override
  String get removeLocalSong => 'Retirer d\'Osound';

  @override
  String get removeLocalSongTitle => 'Retirer ce titre ?';

  @override
  String removeLocalSongMessage(String title) {
    return '« $title » sera retiré d\'Osound, de ses playlists et des favoris. Le fichier d\'origine reste sur votre appareil.';
  }

  @override
  String get errorLocalFileMissing =>
      'Le fichier de ce titre n\'est plus dans Osound. Ajoutez-le à nouveau depuis Bibliothèque → Sur cet appareil.';

  @override
  String dataLocalSongsText(String songs, String size) {
    return '$songs de vos propres fichiers audio, copiés dans Osound ($size). Lus hors ligne, jamais envoyés nulle part. Supprimer efface les copies d\'Osound (et ces titres de vos playlists et favoris), pas vos fichiers d\'origine.';
  }

  @override
  String get clearLocalSongsTitle => 'Supprimer les titres de cet appareil ?';

  @override
  String get clearLocalSongsMessage =>
      'Les copies de vos fichiers audio faites par Osound sont supprimées, et ces titres quittent vos playlists et favoris. Vos fichiers d\'origine ne sont pas touchés.';

  @override
  String get localSongsCleared => 'Titres de cet appareil supprimés';

  @override
  String get infinitePlay => 'Lecture infinie';

  @override
  String get infinitePlayDesc =>
      'Quand la file se termine, Osound continue avec des titres similaires pas encore écoutés. Sans effet quand la répétition est active.';

  @override
  String get transitions => 'Transitions';

  @override
  String get transitionsOff => 'Désactivées';

  @override
  String transitionsSummary(int seconds) {
    return 'Fondu enchaîné $seconds s';
  }

  @override
  String get transitionsSmoothOnly => 'Fondus doux uniquement';

  @override
  String get crossfade => 'Fondu enchaîné entre les titres';

  @override
  String get crossfadeDesc =>
      'La fin d\'un titre se fond dans le suivant. Désactivé entre deux titres du même album, pour ne pas casser les albums faits pour s\'enchaîner sans blanc.';

  @override
  String get crossfadeLength => 'Durée du fondu enchaîné';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get smoothControls =>
      'Fondus doux à la lecture, à la pause et au changement de titre';

  @override
  String get smoothControlsDesc =>
      'Le son monte et descend doucement au lieu d\'être coupé net.';

  @override
  String get fadeLength => 'Durée des fondus';

  @override
  String millisecondsValue(int ms) {
    return '$ms ms';
  }

  @override
  String get transitionsNote =>
      'Le fondu enchaîné joue la fin du titre depuis sa copie sur l\'appareil, qu\'Osound télécharge en entier au début de chaque titre : pas de réseau ni de batterie en plus. Débrancher le casque met toujours en pause immédiatement.';

  @override
  String get theme => 'Thème';

  @override
  String get themeStyle => 'Style';

  @override
  String get themeClassic => 'Classique';

  @override
  String get themeClassicDesc =>
      'Le thème sombre d\'Osound. Le noir économise la batterie sur les écrans OLED.';

  @override
  String get themeColors => 'Couleurs';

  @override
  String get themeColorsDesc =>
      'Vos couleurs d\'accent et de fond, sombres ou claires.';

  @override
  String get themeArtwork => 'Suit le titre';

  @override
  String get themeArtworkDesc =>
      'La couleur d\'accent vient de la pochette du titre en cours.';

  @override
  String get themeImage => 'Image';

  @override
  String get themeImageDesc =>
      'Une image en fond ; les couleurs de l\'app en sont tirées.';

  @override
  String get themeAccent => 'Couleur d\'accent';

  @override
  String get themeOtherColor => 'Une autre couleur';

  @override
  String get themeBackground => 'Fond';

  @override
  String get themeContrastNote =>
      'Les couleurs sont vérifiées : un accent trop proche du fond est éclairci ou foncé pour que textes et boutons restent lisibles.';

  @override
  String get themePicture => 'Image';

  @override
  String get themeBlur => 'Flouter l\'image';

  @override
  String get themeBlurDesc =>
      'Les listes sont plus faciles à lire sur une image floutée.';

  @override
  String get themePictureNote =>
      'L\'image est voilée pour que le texte reste toujours lisible, et dessinée une seule fois : les thèmes ne coûtent pas de batterie en plus. Votre photo est copiée dans le stockage d\'Osound sur cet appareil et n\'en sort jamais.';

  @override
  String get themePhotoError => 'Cette image ne peut pas être utilisée';

  @override
  String get pictureSakura => 'Cerisiers en fleurs';

  @override
  String get pictureStars => 'Nuit étoilée';

  @override
  String get pictureAurora => 'Aurore boréale';

  @override
  String get pictureSunset => 'Coucher de soleil';

  @override
  String get pictureOcean => 'Océan';

  @override
  String get pictureMountains => 'Montagnes dans la brume';

  @override
  String get pictureYourPhoto => 'Votre photo';

  @override
  String tooManySkips(int seconds) {
    return 'Trop de changements rapides : merci de laisser ce titre jouer au moins $seconds s';
  }

  @override
  String get closeIdleDescDesktop =>
      'Par défaut. Fermer la fenêtre pendant la lecture garde la musique (la fenêtre est réduite) ; sans musique, Osound se ferme';

  @override
  String get closeWindowDescDesktop =>
      'Fermer la fenêtre quitte Osound, musique comprise';

  @override
  String get closeLeaveDescDesktop =>
      'Réduire ou fermer la fenêtre : la musique s\'arrête aussi';

  @override
  String get updatesNoteDesktop =>
      'Vérifiées au démarrage de l\'app (une fois, pas en continu), uniquement depuis le dépôt officiel On55db-F/Osound. Sur ordinateur, « Télécharger » ouvre la page de la version : prends le fichier de ton système et installe-le par-dessus la version actuelle. Tes favoris, playlists et réglages sont conservés.';

  @override
  String get updateDesktopKeepsData =>
      'Installe la nouvelle version par-dessus celle-ci : tes favoris, playlists et réglages sont conservés.';

  @override
  String get downloadUpdate => 'Télécharger';

  @override
  String get protUpdatesDesktop =>
      'Cherchées uniquement dans le dépôt officiel, en HTTPS. Sur ordinateur, Osound n\'installe jamais rien tout seul : tu télécharges la nouvelle version depuis sa page.';

  @override
  String get protBackupDesktop =>
      'Les données d\'Osound restent dans son propre dossier sur cet ordinateur et ne partent jamais dans le cloud. Pour déplacer ta bibliothèque, utilise le fichier de sauvegarde dans les Réglages.';

  @override
  String get equalizerDesktopNote =>
      'L\'égaliseur ne fonctionne que sur Android pour l\'instant : sur ordinateur, le lecteur d\'Osound n\'applique pas encore d\'effets audio.';

  @override
  String get soundDoseDesktop =>
      'Sur ordinateur, utilise le limiteur ci-dessus et garde un volume système raisonnable : la plupart des systèmes ne mesurent pas le niveau de ton casque.';

  @override
  String get copyAsText => 'Copier en texte';

  @override
  String get shareTextCopied =>
      'Copié : colle-le dans n\'importe quelle app ou messagerie';

  @override
  String get sourcePipePipeTitle => 'PipePipe';

  @override
  String get sourcePipePipeDesc =>
      'Recommandé. Les extracteurs PipePipe d\'abord ; les instances publiques Invidious seulement après 2 essais ratés';

  @override
  String get sourcePipePipeLabel => 'PipePipe · recommandé';

  @override
  String get sourcePipePipeInfo => 'PipePipe d\'abord, puis Invidious';

  @override
  String get sourcePipePipeInfoDesc =>
      'PipePipe trouve le son sur cet appareil. S\'il échoue deux fois pour un titre, une instance publique Invidious prend le relais.';

  @override
  String get sourcePipePipeNotHere =>
      'PipePipe ne fonctionne que sur Android pour l\'instant : sur cet appareil, ce sont les instances publiques Invidious qui sont utilisées.';

  @override
  String get dataServerPipePipe =>
      'Mode PipePipe : l\'identifiant du titre écouté, envoyé à YouTube par PipePipe, depuis cet appareil. Après 2 essais ratés, il est envoyé à une instance publique Invidious à la place.';
}
