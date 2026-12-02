// =============================================================================
// Constantes globales et interrupteurs de fonctionnalités.
// =============================================================================

/// Nom affiché de l'application.
const kAppName = 'Osound';

/// Met en cache sur disque les pistes écoutées (relecture sans réseau).
///
/// DÉSACTIVÉ pour l'instant : le cache passe par LockCachingAudioSource, qui
/// télécharge le fichier entier d'un coup via un proxy local. Les serveurs de
/// YouTube refusent ou brident souvent ce type de requête, ce qui laissait la
/// lecture bloquée en chargement. Les pistes déjà en cache restent lues.
/// À réactiver avec un téléchargement par morceaux (Range) en arrière-plan.
const kEnableAudioDiskCache = false;

/// Décodage audio déchargé sur le DSP (Android). Gros gain de batterie écran
/// éteint, mais certains appareils annoncent à tort le supporter (coupures,
/// position figée). Mettre à false si des utilisateurs signalent ces bugs.
const kEnableAndroidAudioOffload = true;

/// Délai de "debounce" de la recherche : on n'interroge le réseau que quand
/// l'utilisateur a fini de taper (moins de requêtes = moins de radio).
const kSearchDebounce = Duration(milliseconds: 450);

/// Requête de repli pour la section "Recommandations" quand l'historique est
/// vide (HYPOTHÈSE : choix éditorial à adapter).
const kDefaultDiscoveryQuery = 'top hits';
