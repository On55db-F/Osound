// =============================================================================
// Constantes globales et interrupteurs de fonctionnalités.
// =============================================================================

/// Nom affiché de l'application.
const kAppName = 'Osound';

// Cache disque des pistes : retiré pour l'instant (il passait par
// LockCachingAudioSource, qui télécharge tout le fichier d'un coup et se
// faisait bloquer par YouTube). Les pistes déjà en cache restent lues. À
// refaire au-dessus de ChunkedAudioSource (lib/audio/chunked_audio_source.dart).

/// Décodage audio déchargé sur le DSP (Android). Gros gain de batterie écran
/// éteint, mais certains appareils annoncent à tort le supporter (coupures,
/// position figée, lecteur qui ne démarre jamais).
/// DÉSACTIVÉ tant que la lecture n'est pas validée sur appareil : on écarte
/// cette cause possible du chargement infini. À réactiver ensuite.
const kEnableAndroidAudioOffload = false;

/// Délai de "debounce" de la recherche : on n'interroge le réseau que quand
/// l'utilisateur a fini de taper (moins de requêtes = moins de radio).
const kSearchDebounce = Duration(milliseconds: 450);

/// Requête de repli pour la section "Recommandations" quand l'historique est
/// vide (HYPOTHÈSE : choix éditorial à adapter).
const kDefaultDiscoveryQuery = 'top hits';
