// =============================================================================
// Providers "infrastructure" : les singletons créés dans main.dart et
// injectés dans l'arbre via ProviderScope(overrides: [...]).
//
// Ils lèvent une erreur s'ils ne sont pas surchargés : cela garantit qu'on
// n'en crée jamais une 2e instance par erreur (un seul AudioPlayer !).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/osound_audio_handler.dart';
import '../data/cache/audio_cache.dart';
import '../data/repositories/library_repository.dart';
import '../data/sources/music_source.dart';

/// La source musicale active. Pour changer de fournisseur (Jamendo,
/// Subsonic, fichiers locaux…), il suffit de passer une autre
/// implémentation de [MusicSource] dans main.dart.
final musicSourceProvider = Provider<MusicSource>(
  (ref) => throw UnimplementedError('musicSourceProvider doit être surchargé'),
);

final audioHandlerProvider = Provider<OsoundAudioHandler>(
  (ref) => throw UnimplementedError('audioHandlerProvider doit être surchargé'),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => throw UnimplementedError('libraryRepositoryProvider doit être surchargé'),
);

final audioCacheProvider = Provider<AudioCache>(
  (ref) => throw UnimplementedError('audioCacheProvider doit être surchargé'),
);
