// =============================================================================
// Point d'entrée d'Osound.
//
// Ordre d'initialisation :
//  1. Hive (stockage local) + ouverture des boxes ;
//  2. session audio (catégorie "musique" : gère appels entrants, autres
//     apps, Siri/Assistant…) ;
//  3. cache audio disque ;
//  4. source musicale (derrière l'interface MusicSource) ;
//  5. AudioService.init : crée LE handler unique, relié à la MediaSession
//     Android / au centre de contrôle iOS ;
//  6. ProviderScope avec les singletons injectés.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'audio/osound_audio_handler.dart';
import 'data/cache/audio_cache.dart';
import 'data/repositories/library_repository.dart';
import 'data/sources/innertube/innertube_music_source.dart';
import 'data/sources/music_source.dart';
import 'providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait uniquement (mise en page du lecteur pensée pour le portrait).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 1. Stockage local.
  await Hive.initFlutter('osound');
  final library = await LibraryRepository.open();

  // 2. Session audio.
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // 3. Cache audio.
  final cache = await AudioCache.create();

  // 4. Source musicale. ← Remplacer ici pour changer de fournisseur.
  final MusicSource source = InnerTubeMusicSource();

  // 5. Handler audio (service de premier plan Android / audio iOS).
  final handler = await AudioService.init<OsoundAudioHandler>(
    builder: () => OsoundAudioHandler(source: source, cache: cache, library: library),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'org.osound.osound.channel.audio',
      androidNotificationChannelName: 'Lecture audio',
      androidNotificationChannelDescription: 'Contrôles de lecture Osound',
      androidNotificationIcon: 'drawable/ic_stat_osound',
      // Notification non balayable pendant la lecture…
      androidNotificationOngoing: true,
      // …mais en PAUSE, le service quitte le premier plan : Android peut
      // alors mettre l'app en veille => pas de consommation inutile.
      androidStopForegroundOnPause: true,
      // Pas de bitmap de pochette géant en mémoire pour la notification.
      artDownscaleWidth: 256,
      artDownscaleHeight: 256,
      preloadArtwork: false,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        musicSourceProvider.overrideWithValue(source),
        audioHandlerProvider.overrideWithValue(handler),
        libraryRepositoryProvider.overrideWithValue(library),
        audioCacheProvider.overrideWithValue(cache),
      ],
      // Riverpod 3 réessaie automatiquement les providers en erreur. On le
      // désactive : hors ligne, cela ferait des requêtes en boucle (radio
      // allumée pour rien). L'utilisateur réessaie via le bouton dédié.
      retry: (_, _) => null,
      child: const OsoundApp(),
    ),
  );
}
