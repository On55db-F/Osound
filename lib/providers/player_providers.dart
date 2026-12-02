// =============================================================================
// Player state providers.
//
// Performance rule: each widget watches ONLY what it needs.
//  - the play/pause button watches [isPlayingProvider] (bool);
//  - the progress bar watches [positionProvider] (the only widget
//    rebuilt several times per second);
//  - the title/artwork watch [currentTrackProvider].
// Derived providers use `select`: a position change never rebuilds the
// play button, etc.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/track.dart';
import 'app_lifecycle_provider.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Raw streams from the handler
// -----------------------------------------------------------------------------

final playbackStateProvider = StreamProvider<PlaybackState>((ref) {
  return ref.watch(audioHandlerProvider).playbackState;
});

final currentMediaItemProvider = StreamProvider<MediaItem?>((ref) {
  return ref.watch(audioHandlerProvider).mediaItem;
});

final queueProvider = StreamProvider<List<MediaItem>>((ref) {
  return ref.watch(audioHandlerProvider).queue;
});

/// Position: autoDispose => just_audio's internal timer stops as soon as
/// no widget shows progress (mini-player hidden, app in the
/// background…). This is the main source of CPU wake-ups avoided.
/// Also, when the app goes to the background, the stream is cut (the
/// music keeps playing, only UI updates stop).
final positionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).positionStream;
});

final bufferedPositionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).bufferedPositionStream;
});

/// One-off error messages (SnackBar).
final playerErrorProvider = StreamProvider<String>((ref) {
  return ref.watch(audioHandlerProvider).errorMessages;
});

// -----------------------------------------------------------------------------
// Derived values (fine-grained, to limit rebuilds)
// -----------------------------------------------------------------------------

final isPlayingProvider = Provider<bool>((ref) {
  return ref.watch(playbackStateProvider.select((s) => s.value?.playing ?? false));
});

/// True while resolving the URL or buffering.
final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(playbackStateProvider.select((s) {
    final state = s.value?.processingState;
    return state == AudioProcessingState.loading ||
        state == AudioProcessingState.buffering;
  }));
});

final shuffleModeProvider = Provider<AudioServiceShuffleMode>((ref) {
  return ref.watch(playbackStateProvider
      .select((s) => s.value?.shuffleMode ?? AudioServiceShuffleMode.none));
});

final repeatModeProvider = Provider<AudioServiceRepeatMode>((ref) {
  return ref.watch(playbackStateProvider
      .select((s) => s.value?.repeatMode ?? AudioServiceRepeatMode.none));
});

final currentTrackProvider = Provider<Track?>((ref) {
  final item = ref.watch(currentMediaItemProvider.select((s) => s.value));
  return item == null ? null : Track.fromMediaItem(item);
});

final durationProvider = Provider<Duration>((ref) {
  return ref.watch(currentMediaItemProvider
          .select((s) => s.value?.duration)) ??
      Duration.zero;
});

final currentQueueIndexProvider = Provider<int?>((ref) {
  return ref.watch(playbackStateProvider.select((s) => s.value?.queueIndex));
});

// -----------------------------------------------------------------------------
// Actions (so the UI never calls the handler directly)
// -----------------------------------------------------------------------------

final playerControllerProvider = Provider<PlayerController>(
  (ref) => PlayerController(ref),
);

class PlayerController {
  PlayerController(this._ref);

  final Ref _ref;

  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) =>
      _ref.read(audioHandlerProvider).playTracks(tracks, startIndex: startIndex);

  Future<void> playNext(Track track) =>
      _ref.read(audioHandlerProvider).playNext(track);

  Future<void> addToQueue(Track track) =>
      _ref.read(audioHandlerProvider).addQueueItem(track.toMediaItem());

  Future<void> togglePlay() {
    final handler = _ref.read(audioHandlerProvider);
    return _ref.read(isPlayingProvider) ? handler.pause() : handler.play();
  }

  Future<void> next() => _ref.read(audioHandlerProvider).skipToNext();

  Future<void> previous() => _ref.read(audioHandlerProvider).skipToPrevious();

  Future<void> seek(Duration position) =>
      _ref.read(audioHandlerProvider).seek(position);

  Future<void> skipToQueueItem(int index) =>
      _ref.read(audioHandlerProvider).skipToQueueItem(index);

  Future<void> removeFromQueue(int index) =>
      _ref.read(audioHandlerProvider).removeQueueItemAt(index);

  Future<void> toggleShuffle() {
    final current = _ref.read(shuffleModeProvider);
    return _ref.read(audioHandlerProvider).setShuffleMode(
          current == AudioServiceShuffleMode.none
              ? AudioServiceShuffleMode.all
              : AudioServiceShuffleMode.none,
        );
  }

  /// none -> all -> one -> none (like Spotify).
  Future<void> cycleRepeat() {
    final next = switch (_ref.read(repeatModeProvider)) {
      AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
      AudioServiceRepeatMode.all ||
      AudioServiceRepeatMode.group =>
        AudioServiceRepeatMode.one,
      AudioServiceRepeatMode.one => AudioServiceRepeatMode.none,
    };
    return _ref.read(audioHandlerProvider).setRepeatMode(next);
  }
}
