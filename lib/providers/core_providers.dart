// =============================================================================
// "Infrastructure" providers: the singletons created in main.dart and
// injected into the tree through ProviderScope(overrides: [...]).
//
// They throw if not overridden: this guarantees a 2nd instance is never
// created by mistake (a single AudioPlayer!).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/osound_audio_handler.dart';
import '../data/cache/audio_cache.dart';
import '../data/cache/stream_url_store.dart';
import '../data/local/local_library.dart';
import '../data/repositories/library_repository.dart';
import '../data/settings/app_settings.dart';
import '../data/sources/music_source.dart';
import '../data/sources/pipepipe/pipepipe_source.dart';
import '../data/update/update_service.dart';
import '../l10n/l10n.dart';

/// Modes de source audio disponibles, dans l'ordre souhaité.
/// `pipepipe` est la valeur par défaut.
enum AudioSourceMode {
  pipepipe,
  invidious,
  piped,
  customServer,
  off;

  static AudioSourceMode fromName(String? raw) {
    return AudioSourceMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => AudioSourceMode.pipepipe,
    );
  }

  StreamServerMode toStreamServerMode() => switch (this) {
        AudioSourceMode.pipepipe => StreamServerMode.pipepipe,
        AudioSourceMode.invidious || AudioSourceMode.piped => StreamServerMode.auto,
        AudioSourceMode.customServer => StreamServerMode.manual,
        AudioSourceMode.off => StreamServerMode.off,
      };
}

/// The active music source. To switch provider (Jamendo, Subsonic, local
/// files…), just pass another [MusicSource] implementation in
/// main.dart.
final musicSourceProvider = Provider<MusicSource>(
  (ref) => throw UnimplementedError('musicSourceProvider must be overridden'),
);

/// Source d'extraction PipePipe (avec gestion du PoToken côté natif Android).
final pipePipeSourceProvider = Provider<PipePipeSource>(
  (ref) => throw UnimplementedError('pipePipeSourceProvider must be overridden'),
);

final audioHandlerProvider = Provider<OsoundAudioHandler>(
  (ref) => throw UnimplementedError('audioHandlerProvider must be overridden'),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => throw UnimplementedError('libraryRepositoryProvider must be overridden'),
);

/// Songs from the phone's own files.
final localLibraryProvider = Provider<LocalLibrary>(
  (ref) => throw UnimplementedError('localLibraryProvider must be overridden'),
);

final audioCacheProvider = Provider<AudioCache>(
  (ref) => throw UnimplementedError('audioCacheProvider must be overridden'),
);

final streamUrlStoreProvider = Provider<StreamUrlStore>(
  (ref) => throw UnimplementedError('streamUrlStoreProvider must be overridden'),
);

final appSettingsProvider = Provider<AppSettings>(
  (ref) => throw UnimplementedError('appSettingsProvider must be overridden'),
);

/// Built-in updater (Android). Created on first use.
final updateServiceProvider = Provider<UpdateService>(
  (ref) => UpdateService(ref.read(appSettingsProvider)),
);

/// "Réduire les animations" (Settings). Read once from [AppSettings], then
/// updated by the Settings screen so the whole app follows right away.
final reduceMotionProvider = NotifierProvider<ReduceMotion, bool>(ReduceMotion.new);

class ReduceMotion extends Notifier<bool> {
  @override
  bool build() => ref.read(appSettingsProvider).reduceMotion;

  Future<void> set(bool value) async {
    await ref.read(appSettingsProvider).setReduceMotion(value);
    state = value;
  }

  /// After a settings reset.
  void reload() => state = ref.read(appSettingsProvider).reduceMotion;
}

/// Language chosen by the user, or null before the first-launch language
/// screen. The app follows it right away (no restart).
final languageProvider = NotifierProvider<LanguageChoice, String?>(LanguageChoice.new);

class LanguageChoice extends Notifier<String?> {
  @override
  String? build() => ref.read(appSettingsProvider).language;

  Future<void> set(String code) async {
    await ref.read(appSettingsProvider).setLanguage(code);
    currentL10n = l10nFor(code);
    state = code;
  }
}
