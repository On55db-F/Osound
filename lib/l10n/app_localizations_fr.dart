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
      'Reste sur ton téléphone : rien n\'est enregistré ni envoyé. Copie-le pour signaler un problème.';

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
  String get sourceAutoLabel => 'Automatique (instances publiques)';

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
      'La recherche et les pochettes viennent de YouTube Music. Le son peut passer par un serveur Invidious ou Piped, des projets libres qui gèrent les protections de YouTube de leur côté. La qualité audio est la même dans tous les cas.';

  @override
  String get sourceAutoTitle => 'Automatique';

  @override
  String get sourceAutoDesc =>
      'Instances publiques Invidious et Piped, choisies dans leurs listes officielles (recommandé)';

  @override
  String get sourceManualTitle => 'Mon serveur';

  @override
  String get sourceManualDesc =>
      'Une instance Invidious ou Piped que tu choisis (par exemple la tienne)';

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
  String get serverAddressHelper =>
      'Pour Piped, mets l\'adresse de son API (souvent pipedapi.…)';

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
      'Garde les titres écoutés pour « Récemment écoutés » et les recommandations. Il reste sur ton téléphone.';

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
      'Il reste sur le téléphone et ne garde que le nom des serveurs, jamais les adresses complètes ni les jetons.';

  @override
  String get yourDataIntro =>
      'Osound n\'a ni compte, ni publicité, ni statistiques. Rien n\'est envoyé à On55db ni à personne d\'autre que les serveurs listés plus bas, et seulement ce qu\'il faut pour la musique.';

  @override
  String get storedOnPhone => 'Ce qui est stocké sur ton téléphone';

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
    return '$used sur $limit. Les titres écoutés, pour les rejouer sans réseau. Dossier cache : le système peut le vider s\'il manque de place.';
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
    return '$lines. Étapes de chargement des titres, pour comprendre un problème (bouton 🐞). Noms des serveurs seulement, sans adresse complète. Il ne quitte le téléphone que si tu le copies toi-même.';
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
  String get leavesPhone => 'Ce qui sort du téléphone';

  @override
  String get leavesPhoneNote =>
      'Comme pour toute connexion, chacun de ces serveurs voit ton adresse IP. Tout passe en HTTPS.';

  @override
  String get youtubeServers => 'YouTube et YouTube Music';

  @override
  String get dataYoutubeText =>
      'Tes recherches, l\'identifiant des titres écoutés (pour les infos, les suggestions et le son) et la session anonyme. Quand le son ne passe pas par un serveur Invidious ou Piped, il vient directement de YouTube (googlevideo.com). Jamais ta bibliothèque ni ton historique.';

  @override
  String get streamServerTitle => 'Serveur Invidious ou Piped';

  @override
  String get dataServerAuto =>
      'Mode Automatique : l\'identifiant du titre écouté, envoyé à une instance publique. La liste des instances vient de api.invidious.io et de la documentation Piped sur GitHub (une fois par jour au plus).';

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
      'Ta bibliothèque, ton historique, tes réglages et le journal de diagnostic restent sur le téléphone. Pas de sauvegarde cloud, pas de transfert vers un nouveau téléphone, pas de statistiques d\'usage, pas de rapport de plantage envoyé.';

  @override
  String get clearEverything => 'Tout effacer';

  @override
  String get clearEverythingTitle => 'Tout effacer ?';

  @override
  String get clearEverythingMessage =>
      'Bibliothèque, historique, caches, adresses des flux, session YouTube et journal seront supprimés. Tes réglages sont gardés.';

  @override
  String get everythingCleared => 'Toutes les données ont été effacées';
}
