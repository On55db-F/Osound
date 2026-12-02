// =============================================================================
// OsoundAudioHandler : le cœur de la lecture.
//
// - Hérite de BaseAudioHandler (audio_service) : c'est l'objet que l'OS
//   pilote via la MediaSession Android / MPNowPlayingInfoCenter iOS
//   (écran de verrouillage, centre de contrôle, notifications, casques et
//   écouteurs Bluetooth, Android Auto/Wear…).
// - Utilise un unique AudioPlayer (just_audio) pour tout le cycle de vie.
// - Gère lui-même la file d'attente : les URLs YouTube expirent et coûtent
//   une requête, donc on NE résout PAS toute la playlist d'avance. On résout
//   la piste courante, et on précharge seulement l'URL de la suivante.
//
// Économie de batterie :
//  - une piste déjà écoutée est relue depuis le disque (AudioCache) ;
//  - "audio offload" Android activé : le décodage passe sur le DSP, le CPU
//    peut dormir écran éteint ;
//  - en pause, le service sort du premier plan (androidStopForegroundOnPause
//    dans main.dart) : Android peut alors suspendre l'app ;
//  - application retirée des récents en pause => tout est libéré.
// =============================================================================

import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../core/constants.dart';
import '../core/diagnostics.dart';
import '../core/errors.dart';
import '../data/cache/audio_cache.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import '../data/sources/music_source.dart';
import 'chunked_audio_source.dart';

class OsoundAudioHandler extends BaseAudioHandler with SeekHandler {
  OsoundAudioHandler({
    required this._source,
    required this._cache,
    required this._library,
  }) {
    _init();
  }

  final MusicSource _source;
  final AudioCache _cache;
  final LibraryRepository _library;

  final AudioPlayer _player = AudioPlayer(
    // En-têtes HTTP envoyés NATIVEMENT (ExoPlayer / AVURLAsset) au lieu de
    // passer par le proxy HTTP local de just_audio : un intermédiaire de
    // moins entre le lecteur et les serveurs vidéo, donc moins de blocages.
    useProxyForRequestHeaders: false,
    // Décodage déchargé sur le DSP audio quand l'appareil le supporte.
    androidAudioOffloadPreferences: const AndroidAudioOffloadPreferences(
      audioOffloadMode: kEnableAndroidAudioOffload
          ? AndroidAudioOffloadMode.enabled
          : AndroidAudioOffloadMode.disabled,
    ),
    audioLoadConfiguration: const AudioLoadConfiguration(
      // Tampon plus long que par défaut (50 s) : la radio cellulaire/Wi-Fi
      // travaille par rafales puis se rendort, au lieu de rester active.
      androidLoadControl: AndroidLoadControl(
        minBufferDuration: Duration(seconds: 60),
        maxBufferDuration: Duration(seconds: 180),
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // État de la file d'attente
  // ---------------------------------------------------------------------------

  /// Index (dans queue.value) de la piste courante.
  int? _currentIndex;

  /// Ordre de lecture (permutation des index, mélangée si shuffle).
  List<int> _order = const [];

  /// Position courante dans [_order].
  int _orderPos = 0;

  AudioServiceShuffleMode _shuffleMode = AudioServiceShuffleMode.none;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;

  /// Jeton anti-concurrence : chaque chargement incrémente le jeton ; un
  /// chargement plus ancien qui se termine après un plus récent est ignoré
  /// (cas des appuis rapides sur "suivant").
  int _loadToken = 0;

  /// Vrai pendant un chargement : les erreurs sont alors gérées par
  /// _loadCurrent (et non par _onPlaybackError, pour éviter un double
  /// traitement de la même erreur).
  bool _loading = false;

  int _consecutiveErrors = 0;
  static const _maxConsecutiveErrors = 3;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _errorController = StreamController<String>.broadcast();

  /// Messages d'erreur à afficher (SnackBar) par l'UI.
  Stream<String> get errorMessages => _errorController.stream;

  /// Position de lecture, à cadence adaptée : just_audio calcule l'intervalle
  /// selon la durée de la piste, borné ici entre 200 ms et 1 s. Le stream ne
  /// tourne QUE s'il est écouté (provider autoDispose côté UI).
  Stream<Duration> get positionStream => _player.createPositionStream(
        steps: 800,
        minPeriod: const Duration(milliseconds: 200),
        maxPeriod: const Duration(seconds: 1),
      );

  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;

  int? get currentIndex => _currentIndex;

  // ---------------------------------------------------------------------------
  // Initialisation
  // ---------------------------------------------------------------------------

  void _init() {
    queue.add(const []);

    // Événements du lecteur -> PlaybackState diffusé à l'OS et à l'UI.
    _subscriptions.add(_player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: _onPlaybackError,
    ));
    _subscriptions.add(_player.playingStream.listen((_) => _broadcastState()));

    // Fin de piste -> enchaînement.
    _subscriptions.add(_player.processingStateStream
        .where((s) => s == ProcessingState.completed)
        .listen((_) => _onTrackCompleted()));

    // Durée réelle connue -> mise à jour du MediaItem (barre de progression
    // de l'écran de verrouillage).
    _subscriptions.add(_player.durationStream.listen(_onDurationChanged));

    // Casque débranché / Bluetooth déconnecté -> pause (comportement attendu
    // de toute app musicale).
    AudioSession.instance.then((session) {
      _subscriptions.add(session.becomingNoisyEventStream.listen((_) => pause()));
    });
  }

  // ---------------------------------------------------------------------------
  // API publique utilisée par l'app
  // ---------------------------------------------------------------------------

  /// Remplace la file par [tracks] et lance la lecture à [startIndex].
  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    final items = tracks.map((t) => t.toMediaItem()).toList(growable: false);
    queue.add(items);
    _currentIndex = startIndex.clamp(0, items.length - 1);
    _rebuildOrder();
    await _loadCurrent(autoplay: true);
  }

  /// Insère une piste juste après la piste courante ("Lire ensuite").
  Future<void> playNext(Track track) async {
    final items = [...queue.value];
    if (items.isEmpty || _currentIndex == null) {
      return playTracks([track]);
    }
    final insertAt = _currentIndex! + 1;
    items.insert(insertAt, track.toMediaItem());
    queue.add(items);
    // Les index >= insertAt sont décalés de 1 ; la nouvelle piste vient
    // juste après la courante dans l'ordre de lecture.
    _order = [
      for (final i in _order) i >= insertAt ? i + 1 : i,
    ]..insert(_orderPos + 1, insertAt);
  }

  // ---------------------------------------------------------------------------
  // Contrôles de base (appelés par l'UI ET par l'OS)
  // ---------------------------------------------------------------------------

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.idle &&
        _currentIndex != null) {
      // Après une erreur ou un stop : on recharge la piste courante.
      return _loadCurrent(autoplay: true);
    }
    // Ne pas attendre : le Future de play() ne se termine qu'à la pause.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    _loadToken++;
    _stallWatchdog?.cancel();
    await _player.stop();
    await super.stop(); // diffuse "idle" : audio_service quitte le 1er plan
  }

  @override
  Future<void> skipToNext() async {
    final next = _peekNext(userInitiated: true);
    if (next == null) return;
    _orderPos = next.$1;
    _currentIndex = next.$2;
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToPrevious() async {
    // Comme Spotify : au-delà de 3 s, "précédent" revient au début du titre.
    if (_player.position > const Duration(seconds: 3) || _order.isEmpty) {
      return seek(Duration.zero);
    }
    if (_orderPos > 0) {
      _orderPos--;
    } else if (_repeatMode == AudioServiceRepeatMode.all && _order.length > 1) {
      _orderPos = _order.length - 1; // rebouclage vers la dernière piste
    } else {
      return seek(Duration.zero);
    }
    _currentIndex = _order[_orderPos];
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    _currentIndex = index;
    _orderPos = max(0, _order.indexOf(index));
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> playMediaItem(MediaItem mediaItem) =>
      playTracks([Track.fromMediaItem(mediaItem)]);

  // ---------------------------------------------------------------------------
  // Édition de la file
  // ---------------------------------------------------------------------------

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    final items = [...queue.value, mediaItem];
    queue.add(items);
    _order = [..._order, items.length - 1];
    if (_currentIndex == null) {
      _currentIndex = 0;
      _rebuildOrder();
      await _loadCurrent(autoplay: true);
    }
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    for (final item in mediaItems) {
      await addQueueItem(item);
    }
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    final items = [...queue.value];
    if (index < 0 || index >= items.length) return;
    final removingCurrent = index == _currentIndex;
    items.removeAt(index);
    queue.add(items);

    if (items.isEmpty) {
      _currentIndex = null;
      _order = const [];
      mediaItem.add(null);
      return stop();
    }

    // Recalcule l'ordre en retirant l'index et en décalant les suivants.
    final removedOrderPos = _order.indexOf(index);
    _order = [
      for (final i in _order)
        if (i != index) i > index ? i - 1 : i,
    ];
    if (removedOrderPos >= 0 && removedOrderPos < _orderPos) _orderPos--;

    if (removingCurrent) {
      _orderPos = _orderPos.clamp(0, _order.length - 1);
      _currentIndex = _order[_orderPos];
      await _loadCurrent(autoplay: _player.playing);
    } else if (_currentIndex! > index) {
      _currentIndex = _currentIndex! - 1;
    }
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) =>
      playTracks(queue.map(Track.fromMediaItem).toList());

  // ---------------------------------------------------------------------------
  // Aléatoire / répétition
  // ---------------------------------------------------------------------------

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _shuffleMode = shuffleMode == AudioServiceShuffleMode.none
        ? AudioServiceShuffleMode.none
        : AudioServiceShuffleMode.all;
    _rebuildOrder();
    _broadcastState();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    // "group" n'a pas de sens ici : traité comme "all".
    _repeatMode = repeatMode == AudioServiceRepeatMode.group
        ? AudioServiceRepeatMode.all
        : repeatMode;
    _broadcastState();
  }

  /// Construit [_order] : identité, ou mélange avec la piste courante en tête
  /// (pour que le mélange ne coupe pas le titre en cours).
  void _rebuildOrder() {
    final n = queue.value.length;
    final current = _currentIndex ?? 0;
    if (n == 0) {
      _order = const [];
      _orderPos = 0;
      return;
    }
    if (_shuffleMode == AudioServiceShuffleMode.all) {
      final rest = [for (var i = 0; i < n; i++) if (i != current) i]..shuffle();
      _order = [current, ...rest];
      _orderPos = 0;
    } else {
      _order = List<int>.generate(n, (i) => i);
      _orderPos = current;
    }
  }

  /// (positionDansOrdre, indexDansQueue) de la piste suivante, ou null.
  (int, int)? _peekNext({bool userInitiated = false}) {
    if (_order.isEmpty) return null;
    if (_orderPos + 1 < _order.length) {
      return (_orderPos + 1, _order[_orderPos + 1]);
    }
    // Fin de file : on reboucle si "répéter tout", ou si l'utilisateur
    // appuie explicitement sur "suivant" (comportement Spotify).
    if (_repeatMode == AudioServiceRepeatMode.all || userInitiated) {
      return (0, _order[0]);
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Chargement d'une piste
  // ---------------------------------------------------------------------------
  //
  // Jusqu'à 3 essais par titre, chacun avec une stratégie différente :
  //  1. flux trouvé par la 1re stratégie, téléchargé par Osound (morceaux) ;
  //  2. idem avec une autre stratégie (la précédente passe en dernier) ;
  //  3. une autre stratégie encore, mais lue directement par le lecteur natif
  //     (au cas où le téléchargement par morceaux serait en cause).
  // Chaque étape est notée dans le diagnostic (écran "En lecture").

  static const _maxAttemptsPerTrack = 3;

  /// Jeton du chargement dont l'échec a déjà été traité (évite qu'une même
  /// erreur, remontée à la fois par le lecteur et par le téléchargement, ne
  /// déclenche deux nouveaux essais).
  int _handledFailureToken = -1;

  /// Flux en cours de lecture (pour savoir quelle stratégie écarter s'il
  /// échoue).
  ResolvedStream? _currentStream;
  ChunkedAudioSource? _currentChunked;

  Timer? _stallWatchdog;

  Future<void> _loadCurrent({
    required bool autoplay,
    Duration? startAt,
    int attempt = 1,
  }) async {
    final index = _currentIndex;
    final items = queue.value;
    if (index == null || index >= items.length) return;

    final token = ++_loadToken;
    final item = items[index];
    mediaItem.add(item);
    _loading = true;
    _stallWatchdog?.cancel();
    _currentStream = null;
    _currentChunked = null;

    if (attempt == 1) {
      diag.startTrack(item.id, item.title);
    } else {
      diag.log('Nouvel essai $attempt/$_maxAttemptsPerTrack');
    }

    // Affiche immédiatement "chargement" (spinner UI + OS).
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.loading,
      queueIndex: index,
      updatePosition: Duration.zero,
    ));

    try {
      final source = await _buildSource(item, token: token, attempt: attempt);
      if (token != _loadToken) return; // un chargement plus récent a gagné

      diag.log('Ouverture du flux par le lecteur…');
      final watch = Stopwatch()..start();
      await _setSourceWithTimeout(source, initialPosition: startAt);
      if (token != _loadToken) return;
      diag.log('Lecteur prêt en ${watch.elapsedMilliseconds} ms '
          '(durée ${_player.duration?.inSeconds ?? '?'} s)');

      if (autoplay) unawaited(_player.play());
      _startStallWatchdog(token, item, autoplay: autoplay, attempt: attempt);

      // NB : _consecutiveErrors n'est remis à zéro que quand le son sort
      // vraiment (voir _startStallWatchdog), pas dès que le lecteur est "prêt".
      unawaited(_library.addRecent(Track.fromMediaItem(item)));
      _prefetchNext();
    } on PlayerInterruptedException {
      // Chargement interrompu par un autre setAudioSource : normal.
    } catch (e, st) {
      if (token != _loadToken) return;
      debugPrint('[AudioHandler] échec de chargement ${item.id}: $e\n$st');
      await _handleLoadError(item, e, token: token, autoplay: autoplay, attempt: attempt);
    } finally {
      if (token == _loadToken) _loading = false;
    }
  }

  /// Délai max pour que le lecteur ouvre le flux. Sans ce garde-fou, un
  /// serveur qui ne répond pas laisse l'UI en chargement indéfiniment.
  static const _playerLoadTimeout = Duration(seconds: 20);

  Future<void> _setSourceWithTimeout(AudioSource source, {Duration? initialPosition}) async {
    try {
      await _player
          .setAudioSource(source, initialPosition: initialPosition)
          .timeout(_playerLoadTimeout);
    } on TimeoutException {
      // On libère le chargement bloqué côté natif avant de signaler l'erreur.
      await _player.stop();
      throw StreamUnavailableException(
          'le lecteur n\'a pas pu ouvrir le flux en ${_playerLoadTimeout.inSeconds} s');
    }
  }

  /// Après le démarrage : si le lecteur reste en chargement/mise en tampon
  /// sans que rien n'avance pendant [_stallTimeout], on considère le flux
  /// comme bloqué et on passe à l'essai suivant (au lieu d'un spinner infini).
  static const _stallTimeout = Duration(seconds: 15);

  void _startStallWatchdog(int token, MediaItem item,
      {required bool autoplay, required int attempt}) {
    _stallWatchdog?.cancel();
    var lastProgress = DateTime.now();
    var lastBuffered = _player.bufferedPosition;
    var lastBytes = _currentChunked?.bytesReceived ?? 0;
    var reportedPlaying = false;

    _stallWatchdog = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (token != _loadToken) return timer.cancel();
      final state = _player.processingState;
      final buffered = _player.bufferedPosition;
      final bytes = _currentChunked?.bytesReceived ?? 0;

      if (state == ProcessingState.ready &&
          (_player.playing || !autoplay) &&
          !reportedPlaying) {
        reportedPlaying = true;
        _consecutiveErrors = 0;
        diag.log(autoplay ? 'Lecture en cours ✓' : 'Prêt à lire ✓');
      }
      final waiting = state == ProcessingState.loading || state == ProcessingState.buffering;
      if (!waiting || buffered > lastBuffered || bytes > lastBytes) {
        lastProgress = DateTime.now();
        lastBuffered = buffered;
        lastBytes = bytes;
        // Une fois la lecture bien lancée, plus besoin de surveiller.
        if (reportedPlaying && buffered >= const Duration(seconds: 30)) timer.cancel();
        return;
      }
      if (DateTime.now().difference(lastProgress) >= _stallTimeout) {
        timer.cancel();
        diag.error('Bloqué en ${state.name} depuis ${_stallTimeout.inSeconds} s '
            '(tampon ${buffered.inSeconds} s, ${(bytes / 1024).round()} Ko reçus)');
        unawaited(_player.stop());
        unawaited(_handleLoadError(
          item,
          const StreamUnavailableException('le flux ne délivre plus de données'),
          token: token,
          autoplay: autoplay,
          attempt: attempt,
        ));
      }
    });
  }

  /// Fichier local si disponible, sinon flux réseau.
  Future<AudioSource> _buildSource(MediaItem item,
      {required int token, required int attempt}) async {
    final local = _cache.cachedFile(item.id);
    if (local != null && attempt == 1) {
      diag.log('Lecture depuis le cache disque');
      return AudioSource.file(local.path, tag: item);
    }

    final stream = await _source.resolveStream(item.id);
    _currentStream = stream;

    // Dernier essai : lecture directe par le lecteur natif.
    if (attempt >= _maxAttemptsPerTrack) {
      diag.log('Mode : lecture directe par le lecteur natif');
      return AudioSource.uri(stream.url, headers: stream.headers, tag: item);
    }

    diag.log('Mode : téléchargement par morceaux (Osound)');
    final source = ChunkedAudioSource(
      stream,
      tag: item,
      onFatalError: (error) {
        if (token != _loadToken) return;
        unawaited(_player.stop());
        unawaited(_handleLoadError(item, error,
            token: token, autoplay: true, attempt: attempt));
      },
    );
    _currentChunked = source;
    return source;
  }

  /// Résout en avance l'URL de la piste suivante (1 petite requête) pour que
  /// "suivant" démarre instantanément. On ne télécharge PAS l'audio.
  void _prefetchNext() {
    final next = _peekNext();
    if (next == null) return;
    final id = queue.value[next.$2].id;
    if (_cache.cachedFile(id) != null) return;
    _source.resolveStream(id).then((_) {}, onError: (_) {});
  }

  Future<void> _handleLoadError(MediaItem item, Object error,
      {required int token, required bool autoplay, required int attempt}) async {
    if (token != _loadToken || _handledFailureToken == token) return;
    _handledFailureToken = token;
    _stallWatchdog?.cancel();
    diag.error('Échec : ${_describe(error)}');

    // Flux trouvé mais illisible : on écarte cette stratégie et on réessaie.
    // (Inutile si la résolution elle-même a échoué : toutes les stratégies
    // ont déjà été essayées, ou le réseau est coupé.)
    final stream = _currentStream;
    final resolutionFailed = stream == null && error is SourceException;
    if (!resolutionFailed && attempt < _maxAttemptsPerTrack) {
      _source.invalidate(item.id, failedStrategy: stream?.strategy);
      await _cache.evict(item.id);
      if (token != _loadToken) return;
      await _loadCurrent(autoplay: autoplay, attempt: attempt + 1);
      return;
    }

    _consecutiveErrors++;
    _errorController.add('« ${item.title} » : ${userMessageFor(error)}');

    // Plusieurs échecs d'affilée (réseau coupé, source cassée) : on arrête
    // au lieu de boucler et vider la batterie.
    final next = _peekNext();
    if (_consecutiveErrors >= _maxConsecutiveErrors || next == null) {
      _loading = false;
      diag.error('Arrêt : ${_consecutiveErrors >= _maxConsecutiveErrors ? '$_consecutiveErrors titres en échec d\'affilée' : 'fin de la file'}');
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.error,
        playing: false,
        errorMessage: userMessageFor(error),
      ));
      return;
    }
    diag.log('Passage au titre suivant');
    _orderPos = next.$1;
    _currentIndex = next.$2;
    await _loadCurrent(autoplay: autoplay);
  }

  static String _describe(Object error) {
    final text = error is SourceException ? error.message : error.toString();
    final line = text.split('\n').first;
    return line.length > 300 ? '${line.substring(0, 300)}…' : line;
  }

  /// Erreur pendant la lecture (ex. 403 quand une URL expire en cours de
  /// route après une longue pause) : on recharge à la même position.
  void _onPlaybackError(Object error, StackTrace st) {
    debugPrint('[AudioHandler] erreur de lecture : $error');
    diag.error('Erreur du lecteur : ${_describe(error)}');
    if (_loading) return; // déjà pris en charge par _loadCurrent
    final item = mediaItem.value;
    if (item == null) return;
    final position = _player.position;
    _source.invalidate(item.id);
    _consecutiveErrors++;
    if (_consecutiveErrors >= _maxConsecutiveErrors) {
      _errorController.add(userMessageFor(error));
      return;
    }
    unawaited(_loadCurrent(autoplay: true, startAt: position));
  }

  void _onTrackCompleted() {
    if (_repeatMode == AudioServiceRepeatMode.one) {
      _player.seek(Duration.zero);
      unawaited(_player.play());
      return;
    }
    final next = _peekNext();
    if (next == null) {
      // Fin de la file : pause et retour au début, le service peut quitter
      // le premier plan.
      _player.pause();
      _player.seek(Duration.zero);
      return;
    }
    _orderPos = next.$1;
    _currentIndex = next.$2;
    unawaited(_loadCurrent(autoplay: true));
  }

  void _onDurationChanged(Duration? duration) {
    final item = mediaItem.value;
    final index = _currentIndex;
    if (duration == null || item == null || index == null) return;
    if (item.duration == duration) return;
    final updated = item.copyWith(duration: duration);
    mediaItem.add(updated);
    final items = [...queue.value];
    if (index < items.length && items[index].id == updated.id) {
      items[index] = updated;
      queue.add(items);
    }
  }

  // ---------------------------------------------------------------------------
  // Diffusion de l'état vers l'OS et l'UI
  // ---------------------------------------------------------------------------

  void _broadcastState() {
    final playing = _player.playing;
    final current = playbackState.value;
    // Pendant notre propre phase "loading" (résolution d'URL), le lecteur
    // est encore idle : on ne veut pas écraser l'état "loading".
    final keepLoading = current.processingState == AudioProcessingState.loading &&
        _player.processingState == ProcessingState.idle;

    playbackState.add(current.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.setShuffleMode,
        MediaAction.setRepeatMode,
        MediaAction.skipToQueueItem,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: keepLoading
          ? AudioProcessingState.loading
          : switch (_player.processingState) {
              ProcessingState.idle => AudioProcessingState.idle,
              ProcessingState.loading => AudioProcessingState.loading,
              ProcessingState.buffering => AudioProcessingState.buffering,
              ProcessingState.ready => AudioProcessingState.ready,
              ProcessingState.completed => AudioProcessingState.completed,
            },
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
      shuffleMode: _shuffleMode,
      repeatMode: _repeatMode,
    ));
  }

  // ---------------------------------------------------------------------------
  // Cycle de vie
  // ---------------------------------------------------------------------------

  /// App retirée des récents (Android) : si rien ne joue, on libère tout.
  /// Si la musique joue, on continue (le service de premier plan la garde
  /// en vie et les contrôles restent disponibles sur l'écran de verrouillage).
  @override
  Future<void> onTaskRemoved() async {
    if (!_player.playing) await stop();
  }

  /// Notification balayée (Android, en pause) : arrêt complet.
  @override
  Future<void> onNotificationDeleted() => stop();

  Future<void> dispose() async {
    _stallWatchdog?.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _errorController.close();
    await _player.dispose();
    _source.dispose();
  }
}
