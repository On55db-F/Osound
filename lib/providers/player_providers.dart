// =============================================================================
// Providers de l'état du lecteur.
//
// Règle de performance : chaque widget ne regarde QUE ce dont il a besoin.
//  - le bouton play/pause regarde [isPlayingProvider] (bool) ;
//  - la barre de progression regarde [positionProvider] (seul widget
//    reconstruit plusieurs fois par seconde) ;
//  - le titre/la pochette regardent [currentTrackProvider].
// Les providers dérivés utilisent `select` : un changement de position ne
// reconstruit jamais le bouton play, etc.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/track.dart';
import 'app_lifecycle_provider.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Flux bruts issus du handler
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

/// Position : autoDispose => le timer interne de just_audio s'arrête dès
/// qu'aucun widget n'affiche la progression (mini-lecteur masqué, app en
/// arrière-plan…). C'est la principale source de réveils CPU évitée.
/// De plus, quand l'app passe en arrière-plan, on coupe le flux (la
/// musique continue, seule la mise à jour de l'UI s'arrête).
final positionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).positionStream;
});

final bufferedPositionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).bufferedPositionStream;
});

/// Messages d'erreur ponctuels (SnackBar).
final playerErrorProvider = StreamProvider<String>((ref) {
  return ref.watch(audioHandlerProvider).errorMessages;
});

// -----------------------------------------------------------------------------
// Valeurs dérivées (fines, pour limiter les reconstructions)
// -----------------------------------------------------------------------------

final isPlayingProvider = Provider<bool>((ref) {
  return ref.watch(playbackStateProvider.select((s) => s.value?.playing ?? false));
});

/// Vrai pendant la résolution d'URL ou la mise en mémoire tampon.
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
// Actions (pour que l'UI n'appelle jamais directement le handler)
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

  /// none -> all -> one -> none (comme Spotify).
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
