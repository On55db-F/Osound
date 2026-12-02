// =============================================================================
// AudioCache : cache disque des pistes déjà écoutées.
//
// Principe : pendant la première écoute, just_audio (LockCachingAudioSource)
// écrit le flux dans `<cache>/audio/<id>.m4a.part`, renommé en `<id>.m4a` une
// fois complet. À la réécoute, on lit directement le fichier local :
// zéro réseau = zéro radio allumée = grosse économie de batterie et de data.
//
// Éviction LRU : quand le cache dépasse [maxBytes], on supprime les fichiers
// les moins récemment joués (on "touche" la date de modification à chaque
// lecture).
//
// Les miniatures/pochettes, elles, sont gérées par flutter_cache_manager via
// cached_network_image (cache séparé, voir lib/ui/widgets/artwork.dart).
// =============================================================================

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class AudioCache {
  AudioCache._(this._dir, this.maxBytes);

  final Directory _dir;

  /// Taille max du cache audio. 512 Mo ≈ 500 titres en AAC 128 kb/s.
  /// HYPOTHÈSE : valeur par défaut raisonnable, à exposer dans les réglages.
  final int maxBytes;

  static Future<AudioCache> create({int maxBytes = 512 * 1024 * 1024}) async {
    // Dossier "cache" : l'OS peut le purger si l'espace manque, c'est voulu.
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/audio');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final cache = AudioCache._(dir, maxBytes);
    // Nettoyage des téléchargements interrompus, sans bloquer le démarrage.
    cache._cleanupPartials();
    return cache;
  }

  /// Extension déduite du type MIME : iOS (AVPlayer) a besoin de la bonne
  /// extension pour lire un fichier local.
  static String extensionFor(String? mimeType) =>
      (mimeType ?? '').contains('webm') ? 'webm' : 'm4a';

  /// Fichier cible pour une piste (complet ou à créer).
  File fileFor(String trackId, {String? mimeType}) =>
      File('${_dir.path}/${_safe(trackId)}.${extensionFor(mimeType)}');

  /// Renvoie le fichier complet si la piste est en cache, sinon null.
  File? cachedFile(String trackId) {
    for (final ext in const ['m4a', 'webm']) {
      final f = File('${_dir.path}/${_safe(trackId)}.$ext');
      if (f.existsSync()) {
        // "Touch" pour l'éviction LRU (best effort).
        try {
          f.setLastModifiedSync(DateTime.now());
        } catch (_) {}
        return f;
      }
    }
    return null;
  }

  /// Supprime un fichier corrompu/illisible.
  Future<void> evict(String trackId) async {
    for (final ext in const ['m4a', 'webm']) {
      for (final suffix in const ['', '.part', '.mime']) {
        final f = File('${_dir.path}/${_safe(trackId)}.$ext$suffix');
        if (f.existsSync()) await f.delete();
      }
    }
  }

  /// Applique la limite de taille. Appelé après chaque nouvelle piste.
  /// Le travail disque est fait dans un isolate (compute) pour ne pas
  /// bloquer l'UI.
  Future<void> trim() => compute(_trimDirectory, (_dir.path, maxBytes));

  Future<int> sizeInBytes() => compute(_directorySize, _dir.path);

  Future<void> clear() async {
    if (_dir.existsSync()) {
      await _dir.delete(recursive: true);
      await _dir.create(recursive: true);
    }
  }

  void _cleanupPartials() {
    _dir.list().listen((entity) {
      // Un .part qui date de plus d'une heure = téléchargement abandonné.
      if (entity is File && entity.path.endsWith('.part')) {
        final age = DateTime.now().difference(entity.statSync().modified);
        if (age > const Duration(hours: 1)) entity.delete().ignore();
      }
    }, onError: (_) {});
  }

  static String _safe(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}

// Fonctions top-level exécutées via compute().

int _directorySize(String path) {
  final dir = Directory(path);
  if (!dir.existsSync()) return 0;
  return dir
      .listSync()
      .whereType<File>()
      .fold<int>(0, (sum, f) => sum + f.lengthSync());
}

void _trimDirectory((String, int) args) {
  final (path, maxBytes) = args;
  final dir = Directory(path);
  if (!dir.existsSync()) return;
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => !f.path.endsWith('.part') && !f.path.endsWith('.mime'))
      .toList();
  var total = files.fold<int>(0, (sum, f) => sum + f.lengthSync());
  if (total <= maxBytes) return;

  // Les plus anciens (moins récemment lus) en premier.
  files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
  for (final f in files) {
    if (total <= maxBytes) break;
    total -= f.lengthSync();
    f.deleteSync();
    final mime = File('${f.path}.mime');
    if (mime.existsSync()) mime.deleteSync();
  }
}
