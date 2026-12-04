// =============================================================================
// OsoundAudioHandler: the heart of playback.
//
// - Extends BaseAudioHandler (audio_service): this is the object the OS
//   drives through the Android MediaSession / iOS MPNowPlayingInfoCenter
//   (lock screen, control center, notifications, Bluetooth headsets and
//   earbuds, Android Auto/Wear…).
// - Uses a single AudioPlayer (just_audio) for the whole lifecycle.
// - Manages the queue itself: YouTube URLs expire and cost a request, so
//   the whole playlist is NOT resolved upfront. Only the current track is
//   resolved, and only the next track's URL is prefetched.
//
// Battery savings:
//  - a track already played is replayed from disk (AudioCache);
//  - Android "audio offload" (kEnableAndroidAudioOffload): decoding runs on
//    the DSP, the CPU can sleep with the screen off;
//  - when paused, the service leaves the foreground
//    (androidStopForegroundOnPause in main.dart): Android can then suspend the app;
//  - app removed from recents while paused => everything is released
//    (or even while playing, if the user chose "stop when the window is
//    closed", see core/app_close.dart).
//
// Sound (audio/sound_settings.dart): volume normalization and the volume
// limiter go through the player volume (every platform); raising a quiet
// track and the equalizer use Android's audio effects, attached to this
// player only. iOS: just_audio's iOS player has no audio effects, so there
// is no equalizer and normalization only lowers loud tracks.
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
import '../data/cache/loudness_store.dart';
import '../data/local/local_library.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import '../data/settings/app_settings.dart';
import '../data/sources/music_source.dart';
import '../l10n/l10n.dart';
import 'chunked_audio_source.dart';
import 'sound_settings.dart';

class OsoundAudioHandler extends BaseAudioHandler with SeekHandler {
  OsoundAudioHandler({
    required this._source,
    required this._cache,
    required this._library,
    this._loudness,
    this._local,
    this._sound = const SoundConfig(),
    bool attachEffects = true,
  })  : _equalizer = attachEffects && _effectsPlatform ? AndroidEqualizer() : null,
        _enhancer = attachEffects && _effectsPlatform ? AndroidLoudnessEnhancer() : null {
    _player = _createPlayer();
    _init();
  }

  final MusicSource _source;
  final AudioCache _cache;
  final LibraryRepository _library;

  /// Loudness of tracks already played (normalization of disk replays).
  final LoudnessStore? _loudness;

  /// Songs from the phone's own files ("local:" ids).
  final LocalLibrary? _local;

  /// Android only: just_audio has no audio effects on iOS.
  static bool get _effectsPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Android's audio effects, attached to this player only. Null when not
  /// attached: iOS, or both normalization and the equalizer were off at
  /// launch (Compatibility preset: nothing device-specific in the audio
  /// path; turning them back on applies at the next launch).
  final AndroidEqualizer? _equalizer;
  final AndroidLoudnessEnhancer? _enhancer;

  /// Whether the equalizer can work right now.
  bool get equalizerAvailable => _equalizer != null;

  SoundConfig _sound;

  /// Loudness of the current track (null = unknown).
  double? _trackLoudness;

  /// What Osound does once out of sight (Settings > Battery).
  CloseBehavior closeBehavior = CloseBehavior.idle;

  /// Download the start of the next track ahead of time (Settings screen,
  /// on by default).
  bool prefetchNextHead = true;

  late final AudioPlayer _player;

  /// The Osound logo as an image file: shown by the media notification (and
  /// lock screen, car, watch) for songs that have no artwork, instead of
  /// the system's generic music note. Set once it is written (main.dart).
  Uri? fallbackArtUri;

  /// [item] as the OS should show it: with the Osound logo when it has no
  /// artwork of its own.
  MediaItem _forSystem(MediaItem item) {
    final art = fallbackArtUri;
    if (item.artUri != null || art == null) return item;
    return item.copyWith(
        artUri: art, extras: {...?item.extras, Track.fallbackArtKey: true});
  }

  AudioPlayer _createPlayer() => AudioPlayer(
    audioPipeline: AudioPipeline(androidAudioEffects: [
      if (_equalizer != null) _equalizer,
      if (_enhancer != null) _enhancer,
    ]),
    // HTTP headers sent NATIVELY (ExoPlayer / AVURLAsset) instead of going
    // through just_audio's local HTTP proxy: one less middleman between the
    // player and the video servers, hence less blocking.
    useProxyForRequestHeaders: false,
    // Decoding offloaded to the audio DSP when the device supports it.
    androidAudioOffloadPreferences: const AndroidAudioOffloadPreferences(
      audioOffloadMode: kEnableAndroidAudioOffload
          ? AndroidAudioOffloadMode.enabled
          : AndroidAudioOffloadMode.disabled,
    ),
    audioLoadConfiguration: const AudioLoadConfiguration(
      // Longer buffer than the default (50 s): the cellular/Wi-Fi radio
      // works in bursts then goes back to sleep, instead of staying active.
      androidLoadControl: AndroidLoadControl(
        minBufferDuration: Duration(seconds: 60),
        maxBufferDuration: Duration(seconds: 180),
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // Queue state
  // ---------------------------------------------------------------------------

  /// Index (in queue.value) of the current track.
  int? _currentIndex;

  /// Play order (permutation of indexes, shuffled if shuffle is on).
  List<int> _order = const [];

  /// Current position in [_order].
  int _orderPos = 0;

  AudioServiceShuffleMode _shuffleMode = AudioServiceShuffleMode.none;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;

  /// Concurrency token: each load increments the token; an older load
  /// that finishes after a newer one is ignored (rapid taps on
  /// "next").
  int _loadToken = 0;

  /// True during a load: errors are then handled by _loadCurrent (and not
  /// by _onPlaybackError, to avoid handling the same error
  /// twice).
  bool _loading = false;

  int _consecutiveErrors = 0;
  static const _maxConsecutiveErrors = 3;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _errorController = StreamController<String>.broadcast();

  /// Error messages for the UI to show (SnackBar).
  Stream<String> get errorMessages => _errorController.stream;

  /// Playback position at an adapted rate: just_audio computes the interval
  /// from the track duration, bounded here between 200 ms and 1 s. The
  /// stream ONLY runs while listened to (autoDispose provider on the UI side).
  Stream<Duration> get positionStream => _player.createPositionStream(
        steps: 800,
        minPeriod: const Duration(milliseconds: 200),
        maxPeriod: const Duration(seconds: 1),
      );

  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;

  int? get currentIndex => _currentIndex;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  void _init() {
    queue.add(const []);

    // Equalizer: on/off now, band gains once the phone's bands are known
    // (when the player opens its first track).
    unawaited(_applyEqualizer());
    _equalizer?.parameters.then((_) => _applyEqualizer()).ignore();

    // Player events -> PlaybackState broadcast to the OS and the UI.
    _subscriptions.add(_player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: _onPlaybackError,
    ));
    _subscriptions.add(_player.playingStream.listen((_) => _broadcastState()));

    // The notification's heart follows likes made anywhere (app, other
    // device restored from a backup…), and switches with the track.
    _subscriptions.add(_library.watchFavoriteIds().skip(1).listen((_) => _broadcastState()));
    _subscriptions.add(mediaItem.map((item) => item?.id).distinct().skip(1)
        .listen((_) => _broadcastState()));

    // Each player state change goes to the diagnostics log, so a log shows
    // exactly which step playback stopped at (loading, buffering, ready…).
    _subscriptions.add(_player.processingStateStream
        .distinct()
        .listen((s) => diag.log('État du lecteur : ${_stateLabel(s)}')));

    // End of track -> move on.
    _subscriptions.add(_player.processingStateStream
        .where((s) => s == ProcessingState.completed)
        .listen((_) => _onTrackCompleted()));

    // Real duration known -> update the MediaItem (lock screen progress
    // bar).
    _subscriptions.add(_player.durationStream.listen(_onDurationChanged));

    // Headphones unplugged / Bluetooth disconnected -> pause (expected
    // behavior of any music app).
    AudioSession.instance.then((session) {
      _subscriptions.add(session.becomingNoisyEventStream.listen((_) => pause()));
    });
  }

  // ---------------------------------------------------------------------------
  // Public API used by the app
  // ---------------------------------------------------------------------------

  /// Replaces the queue with [tracks] and starts playback at [startIndex].
  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    final items = tracks.map((t) => t.toMediaItem()).toList(growable: false);
    queue.add(items);
    _currentIndex = startIndex.clamp(0, items.length - 1);
    _rebuildOrder();
    _consecutiveErrors = 0; // the user picked a track: fresh start
    await _loadCurrent(autoplay: true);
  }

  /// Inserts a track right after the current one ("Play next").
  Future<void> playNext(Track track) async {
    final items = [...queue.value];
    if (items.isEmpty || _currentIndex == null) {
      return playTracks([track]);
    }
    final insertAt = _currentIndex! + 1;
    items.insert(insertAt, track.toMediaItem());
    queue.add(items);
    // Indexes >= insertAt shift by 1; the new track comes right after the
    // current one in the play order.
    _order = [
      for (final i in _order) i >= insertAt ? i + 1 : i,
    ]..insert(_orderPos + 1, insertAt);
  }

  // ---------------------------------------------------------------------------
  // Basic controls (called by the UI AND the OS)
  // ---------------------------------------------------------------------------

  @override
  Future<void> play() async {
    final failed = playbackState.value.processingState == AudioProcessingState.error;
    if ((_player.processingState == ProcessingState.idle || failed) &&
        _currentIndex != null) {
      // After an error or a stop: reload the current track. The user asked
      // for it, so the "failures in a row" count starts again.
      _consecutiveErrors = 0;
      return _loadCurrent(autoplay: true);
    }
    // Don't await: play()'s Future only completes on pause.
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
    await super.stop(); // broadcasts "idle": audio_service leaves the foreground
  }

  @override
  Future<void> skipToNext() async {
    final next = _peekNext(userInitiated: true);
    if (next == null) return;
    _orderPos = next.$1;
    _currentIndex = next.$2;
    _consecutiveErrors = 0;
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToPrevious() async {
    // Like Spotify: past 3 s, "previous" goes back to the start of the track.
    if (_player.position > const Duration(seconds: 3) || _order.isEmpty) {
      return seek(Duration.zero);
    }
    if (_orderPos > 0) {
      _orderPos--;
    } else if (_repeatMode == AudioServiceRepeatMode.all && _order.length > 1) {
      _orderPos = _order.length - 1; // wrap around to the last track
    } else {
      return seek(Duration.zero);
    }
    _currentIndex = _order[_orderPos];
    _consecutiveErrors = 0;
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    _currentIndex = index;
    _orderPos = max(0, _order.indexOf(index));
    _consecutiveErrors = 0;
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> playMediaItem(MediaItem mediaItem) =>
      playTracks([Track.fromMediaItem(mediaItem)]);

  // ---------------------------------------------------------------------------
  // Queue editing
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

    // Recompute the order by removing the index and shifting the next ones.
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
  // Shuffle / repeat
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
    // "group" makes no sense here: treated as "all".
    _repeatMode = repeatMode == AudioServiceRepeatMode.group
        ? AudioServiceRepeatMode.all
        : repeatMode;
    _broadcastState();
  }

  // ---------------------------------------------------------------------------
  // Notification buttons (like, repeat)
  // ---------------------------------------------------------------------------

  static const _likeAction = 'osound.like';
  static const _repeatAction = 'osound.repeat';

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) async {
    switch (name) {
      case _likeAction:
        final item = mediaItem.value;
        if (item != null) await _library.toggleFavorite(Track.fromMediaItem(item));
      case _repeatAction:
        // Same cycle as the app's button: off -> all -> one -> off.
        await setRepeatMode(switch (_repeatMode) {
          AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
          AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => AudioServiceRepeatMode.one,
          AudioServiceRepeatMode.one => AudioServiceRepeatMode.none,
        });
      default:
        return super.customAction(name, extras);
    }
  }

  /// Heart in the notification: filled when the current track is liked.
  /// Icons are drawables in android/app/src/main/res/drawable (kept in
  /// release builds by res/raw/keep.xml, as they are only named here).
  MediaControl _likeControl() {
    final id = mediaItem.value?.id;
    final liked = id != null && _library.isFavorite(id);
    return MediaControl.custom(
      androidIcon: liked ? 'drawable/ic_notif_favorite' : 'drawable/ic_notif_favorite_border',
      label: liked ? currentL10n.removeFromFavorites : currentL10n.addToFavorites,
      name: _likeAction,
    );
  }

  /// Repeat in the notification: dimmed when off, "1" for repeat one.
  MediaControl _repeatControl() {
    final (icon, label) = switch (_repeatMode) {
      AudioServiceRepeatMode.none => ('drawable/ic_notif_repeat_off', currentL10n.repeatOff),
      AudioServiceRepeatMode.one => ('drawable/ic_notif_repeat_one', currentL10n.repeatOne),
      _ => ('drawable/ic_notif_repeat', currentL10n.repeatAll),
    };
    return MediaControl.custom(androidIcon: icon, label: label, name: _repeatAction);
  }

  /// Builds [_order]: identity, or shuffled with the current track first
  /// (so shuffling doesn't cut the track being played).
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

  /// (positionInOrder, indexInQueue) of the next track, or null.
  (int, int)? _peekNext({bool userInitiated = false}) {
    if (_order.isEmpty) return null;
    if (_orderPos + 1 < _order.length) {
      return (_orderPos + 1, _order[_orderPos + 1]);
    }
    // End of queue: wrap around if "repeat all", or if the user explicitly
    // presses "next" (Spotify behavior).
    if (_repeatMode == AudioServiceRepeatMode.all || userInitiated) {
      return (0, _order[0]);
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Loading a track
  // ---------------------------------------------------------------------------
  //
  // Up to 3 attempts per track, each with a different strategy:
  //  1. stream found by the 1st strategy, downloaded by Osound (chunks);
  //  2. same with another strategy (the previous one goes last);
  //  3. yet another strategy, but played directly by the native player
  //     (in case the chunked download is to blame).
  // Each step is recorded in the diagnostics ("Now Playing" screen).

  static const _maxAttemptsPerTrack = 3;

  /// Token of the load whose failure was already handled (prevents the same
  /// error, reported by both the player and the download, from triggering
  /// two new attempts).
  int _handledFailureToken = -1;

  /// Stream currently playing (to know which strategy to skip if it
  /// fails).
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
    mediaItem.add(_forSystem(item));
    _loading = true;
    _stallWatchdog?.cancel();
    _currentStream = null;
    _currentChunked?.closeCache();
    _currentChunked = null;

    if (attempt == 1) {
      diag.startTrack(item.id, item.title);
    } else {
      diag.log('Nouvel essai $attempt/$_maxAttemptsPerTrack');
    }

    // Show "loading" right away (UI spinner + OS).
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.loading,
      queueIndex: index,
      updatePosition: Duration.zero,
    ));

    try {
      final source = await _buildSource(item, token: token, attempt: attempt)
          .timeout(_buildSourceTimeout,
              onTimeout: () => throw StreamUnavailableException(
                  'aucun flux prêt après ${_buildSourceTimeout.inSeconds} s'));
      if (token != _loadToken) return; // a newer load won

      // Volume for this track (normalization + limiter), set before the
      // first sample plays.
      final reported = _currentStream?.loudnessDb;
      if (reported != null) _loudness?.put(item.id, reported);
      _trackLoudness = reported ?? _loudness?.get(item.id);
      await _applyGain(log: true);

      diag.log('Ouverture du flux par le lecteur…');
      final watch = Stopwatch()..start();
      await _setSourceWithTimeout(source, initialPosition: startAt);
      if (token != _loadToken) return;
      diag.log('Lecteur prêt en ${watch.elapsedMilliseconds} ms '
          '(durée ${_player.duration?.inSeconds ?? '?'} s)');

      if (autoplay) {
        diag.log('Lecture demandée');
        unawaited(_player.play());
      }
      _startStallWatchdog(token, item, autoplay: autoplay, attempt: attempt);

      // NB: _consecutiveErrors is only reset once sound actually comes out
      // (see _startStallWatchdog), not as soon as the player is "ready".
      unawaited(_library.addRecent(Track.fromMediaItem(item)));
      _prefetchNext();
    } on PlayerInterruptedException {
      // Load interrupted by another setAudioSource: expected.
    } catch (e, st) {
      if (token != _loadToken) return;
      debugPrint('[AudioHandler] load failed ${item.id}: $e\n$st');
      await _handleLoadError(item, e, token: token, autoplay: autoplay, attempt: attempt);
    } finally {
      if (token == _loadToken) _loading = false;
    }
  }

  /// Safety net around stream resolution: whatever happens inside the
  /// source, loading never waits longer than this.
  static const _buildSourceTimeout = Duration(seconds: 55);

  /// Max delay for the player to open the stream. Without this safeguard, a
  /// server that doesn't answer leaves the UI loading forever.
  static const _playerLoadTimeout = Duration(seconds: 20);

  Future<void> _setSourceWithTimeout(AudioSource source, {Duration? initialPosition}) async {
    try {
      await _player
          .setAudioSource(source, initialPosition: initialPosition)
          .timeout(_playerLoadTimeout);
    } on TimeoutException {
      // Release the stuck native load before reporting the error.
      await _player.stop();
      throw StreamUnavailableException(
          'le lecteur n\'a pas pu ouvrir le flux en ${_playerLoadTimeout.inSeconds} s');
    }
  }

  /// After starting: if the player stays loading/buffering with no progress
  /// for [_stallTimeout], the stream is considered stuck and the next
  /// attempt starts (instead of an endless spinner).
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
        // Once playback is well under way, no need to keep watching.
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

  /// Local file if available, otherwise network stream.
  Future<AudioSource> _buildSource(MediaItem item,
      {required int token, required int attempt}) async {
    if (isLocalTrackId(item.id)) {
      // A song from the phone: no network, no cache, nothing to resolve.
      final file = _local?.fileFor(item.id);
      if (file == null) throw const LocalFileMissingException('fichier local introuvable');
      diag.log('Lecture d\'un fichier du téléphone');
      return AudioSource.file(file.path, tag: item);
    }
    final local = _cache.cachedFile(item.id);
    if (local != null && attempt == 1) {
      diag.log('Lecture depuis le cache disque');
      return AudioSource.file(local.path, tag: item);
    }

    final stream = await _source.resolveStream(item.id);
    _currentStream = stream;
    diag.log('Flux reçu par le lecteur (${stream.strategy.isEmpty ? 'cache' : stream.strategy})');

    // Last attempt: direct playback by the native player.
    if (attempt >= _maxAttemptsPerTrack) {
      diag.log('Mode : lecture directe par le lecteur natif');
      return AudioSource.uri(stream.url, headers: stream.headers, tag: item);
    }

    diag.log('Mode : téléchargement par morceaux (Osound)');
    final source = ChunkedAudioSource(
      stream,
      tag: item,
      cache: kEnableDiskCache
          ? _cacheTarget(item.id, stream, onComplete: () {
              if (token == _loadToken) _prefetchNextHead();
            })
          : null,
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

  CacheTarget _cacheTarget(String id, ResolvedStream stream,
          {required void Function() onComplete}) =>
      CacheTarget(
        part: _cache.partFor(id, mimeType: stream.mimeType),
        meta: _cache.metaFor(id, mimeType: stream.mimeType),
        complete: _cache.fileFor(id, mimeType: stream.mimeType),
        onComplete: () {
          unawaited(_cache.trim());
          onComplete();
        },
      );

  /// Log prefix of everything done in the background for the next track,
  /// so these lines are not mistaken for the current track's.
  static const _nextTag = '[titre suivant] ';

  /// Resolves the next track's URL ahead of time (1 small request) so that
  /// "next" starts instantly. The audio is NOT downloaded here. Only the
  /// first, cheap strategy is tried (resolveStream's prefetch mode): if it
  /// fails, the full search runs when the track starts.
  void _prefetchNext() {
    final next = _peekNext();
    if (next == null) return;
    final item = queue.value[next.$2];
    if (isLocalTrackId(item.id) || _cache.cachedFile(item.id) != null) {
      // Current track AND next one from disk: nothing to download.
      return;
    }
    diag.tagged(_nextTag, () {
      diag.log('Préchargement : ${item.title} (${item.id})');
      return _source.resolveStream(item.id, prefetch: true);
    }).then((_) {
      // Current track already on disk: the network is free now.
      if (_currentChunked == null) _prefetchNextHead();
    }, onError: (_) {});
  }

  /// Head prefetch in progress (only one at a time).
  ChunkedAudioSource? _headPrefetch;

  /// Downloads the first chunk (~30 s of audio) of the next track, once the
  /// current one is fully downloaded: the radio does it in the same burst,
  /// and the next track starts from disk without waiting for the network.
  void _prefetchNextHead() {
    if (!kEnableDiskCache ||
        !kPrefetchNextHead ||
        !prefetchNextHead ||
        _headPrefetch != null) {
      return;
    }
    final next = _peekNext();
    if (next == null) return;
    final id = queue.value[next.$2].id;
    if (isLocalTrackId(id) || _cache.cachedFile(id) != null) return;
    diag.tagged(_nextTag, () => _source.resolveStream(id, prefetch: true))
        .then((stream) => diag.tagged(_nextTag, () async {
      if (_headPrefetch != null) return;
      final source = ChunkedAudioSource(
        stream,
        // The head can't be downloaded: this stream is not reused when the
        // track starts (another instance or strategy is tried instead), and
        // what was written is thrown away.
        onFatalError: (error) {
          _source.invalidate(id,
              failedStrategy: stream.strategy, failed: stream, error: error);
          unawaited(_cache.evict(id));
        },
        cache: _cacheTarget(id, stream, onComplete: () {}),
      );
      _headPrefetch = source;
      try {
        await source.prefetchHead();
      } finally {
        _headPrefetch = null;
      }
    }), onError: (_) {});
  }

  Future<void> _handleLoadError(MediaItem item, Object error,
      {required int token, required bool autoplay, required int attempt}) async {
    if (token != _loadToken || _handledFailureToken == token) return;
    _handledFailureToken = token;
    _stallWatchdog?.cancel();
    diag.error('Échec (essai $attempt/$_maxAttemptsPerTrack) : ${_describe(error)}');

    // Stream found but unplayable: skip this strategy and retry.
    // (Pointless if resolution itself failed: every strategy has already
    // been tried, or the network is down.)
    final stream = _currentStream;
    // A local file plays the same way every time: no point retrying.
    final resolutionFailed =
        (stream == null && error is SourceException) || isLocalTrackId(item.id);
    if (!resolutionFailed && attempt < _maxAttemptsPerTrack) {
      _source.invalidate(item.id,
          failedStrategy: stream?.strategy, failed: stream, error: error);
      await _cache.evict(item.id);
      if (token != _loadToken) return;
      await _loadCurrent(autoplay: autoplay, attempt: attempt + 1);
      return;
    }

    _consecutiveErrors++;
    _errorController.add(currentL10n.playerError(item.title, userMessageFor(error)));

    // Several failures in a row (network down, broken source): stop
    // instead of looping and draining the battery.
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

  static String _stateLabel(ProcessingState state) => switch (state) {
        ProcessingState.idle => 'inactif',
        ProcessingState.loading => 'ouverture',
        ProcessingState.buffering => 'mise en mémoire tampon',
        ProcessingState.ready => 'prêt',
        ProcessingState.completed => 'terminé',
      };

  static String _describe(Object error) {
    final text = error is SourceException ? error.message : error.toString();
    final line = text.split('\n').first;
    return line.length > 300 ? '${line.substring(0, 300)}…' : line;
  }

  /// Error during playback (e.g. 403 when a URL expires mid-way after a
  /// long pause): reload at the same position.
  void _onPlaybackError(Object error, StackTrace st) {
    debugPrint('[AudioHandler] playback error: $error');
    diag.error('Erreur du lecteur : ${_describe(error)}');
    if (_loading) return; // already handled by _loadCurrent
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
      // End of queue: pause and go back to the start, the service can
      // leave the foreground.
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
    if (isLocalTrackId(item.id)) unawaited(_local?.setDuration(item.id, duration));
    final items = [...queue.value];
    if (index < items.length && items[index].id == updated.id) {
      // The queue keeps the song's own artwork (not the logo stand-in).
      items[index] = items[index].copyWith(duration: duration);
      queue.add(items);
    }
  }

  // ---------------------------------------------------------------------------
  // Broadcasting state to the OS and the UI
  // ---------------------------------------------------------------------------

  void _broadcastState() {
    final playing = _player.playing;
    final current = playbackState.value;
    // During our own "loading" phase (URL resolution), the player is still
    // idle: we don't want to overwrite the "loading" state.
    final keepLoading = current.processingState == AudioProcessingState.loading &&
        _player.processingState == ProcessingState.idle;

    playbackState.add(current.copyWith(
      // Previous, play/pause, next, then like and repeat. The heart sits
      // between "next" and repeat, so repeat is not right next to "next"
      // and a tap meant for one doesn't land on the other. Android 13+
      // shows the last two as the media controls' extra buttons; the
      // compact view (and older lock screens) keep the first three.
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        _likeControl(),
        _repeatControl(),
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
  // Sound: normalization, equalizer, limiter
  // ---------------------------------------------------------------------------

  /// New sound settings (Settings screen, presets).
  Future<void> setSound(SoundConfig sound) async {
    _sound = sound;
    await _applyGain();
    await _applyEqualizer();
  }

  Future<void> _applyGain({bool log = false}) async {
    final gain = computeOutputGain(
      normalizationDb: _sound.normalization ? normalizationGainDb(_trackLoudness) : 0,
      eqPeakDb: _equalizer == null ? 0 : _sound.activeEqPeakDb,
      limiterDb: _sound.limiterDb,
      canBoost: _enhancer != null,
    );
    if (log && (_sound.normalization || _sound.limiterDb < 0)) {
      diag.log('Volume : ${_trackLoudness == null ? 'volume du titre inconnu' : 'titre à ${_trackLoudness!.toStringAsFixed(1)} dB'}'
          ' → $gain');
    }
    try {
      await _player.setVolume(gain.volume);
      final enhancer = _enhancer;
      if (enhancer != null) {
        if (gain.boostDb > 0) {
          await enhancer.setTargetGain(gain.boostDb);
          if (!enhancer.enabled) await enhancer.setEnabled(true);
        } else if (enhancer.enabled) {
          await enhancer.setEnabled(false);
        }
      }
    } catch (e) {
      // An audio effect the phone refuses must never stop the music.
      diag.error('Réglage du volume impossible : $e');
    }
  }

  Future<void> _applyEqualizer() async {
    final eq = _equalizer;
    if (eq == null) return;
    try {
      if (eq.enabled != _sound.eqEnabled) await eq.setEnabled(_sound.eqEnabled);
      if (!_sound.eqEnabled) return;
      // Known once the player has opened its first track.
      final params = await eq.parameters.timeout(const Duration(seconds: 2));
      final curve = _sound.curve;
      for (final band in params.bands) {
        final gain = eqGainAt(curve, band.centerFrequency)
            .clamp(params.minDecibels, params.maxDecibels);
        if (band.gain != gain) await band.setGain(gain);
      }
    } on TimeoutException {
      // No track opened yet: applied when the first one is (see _init).
    } catch (e) {
      diag.error('Égaliseur indisponible : $e');
    }
  }

  /// The phone's equalizer bands (center frequency, Hz) and gain range, or
  /// null if not known yet (no track opened since launch) or unavailable.
  Future<({List<double> frequencies, double min, double max})?> equalizerBands() async {
    final eq = _equalizer;
    if (eq == null) return null;
    try {
      final p = await eq.parameters.timeout(const Duration(milliseconds: 800));
      return (
        frequencies: [for (final b in p.bands) b.centerFrequency],
        min: p.minDecibels,
        max: p.maxDecibels,
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// App removed from recents (Android): by default, release everything if
  /// nothing is playing, and keep going if music is playing (the foreground
  /// service keeps it alive, controls stay on the lock screen). With "stop
  /// when the window is closed" (or "as soon as it leaves the screen"),
  /// everything stops, music included.
  @override
  Future<void> onTaskRemoved() async {
    if (closeBehavior != CloseBehavior.idle || !_player.playing) await stop();
  }

  /// Notification swiped away (Android, paused): full stop.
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
