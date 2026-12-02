// =============================================================================
// Modèle Track : la représentation interne (indépendante de la source) d'une
// piste. Toute l'app manipule des Track ; seule la couche "source" sait d'où
// elles viennent (InnerTube aujourd'hui, autre chose demain).
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.thumbnailUrl,
    this.duration,
  });

  /// Identifiant propre à la source (ex. videoId YouTube).
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? thumbnailUrl;
  final Duration? duration;

  // ---------------------------------------------------------------------------
  // Conversion <-> MediaItem (audio_service).
  // Le MediaItem est ce que voit l'OS (écran de verrouillage, Bluetooth, etc.).
  // ---------------------------------------------------------------------------

  MediaItem toMediaItem() => MediaItem(
        id: id,
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        artUri: thumbnailUrl != null ? Uri.tryParse(thumbnailUrl!) : null,
      );

  factory Track.fromMediaItem(MediaItem item) => Track(
        id: item.id,
        title: item.title,
        artist: item.artist ?? '',
        album: item.album,
        thumbnailUrl: item.artUri?.toString(),
        duration: item.duration,
      );

  // ---------------------------------------------------------------------------
  // Sérialisation en Map pour Hive (pas de génération de code nécessaire :
  // on stocke des Map simples, ce qui évite build_runner et les adapters).
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'thumbnailUrl': thumbnailUrl,
        'durationMs': duration?.inMilliseconds,
      };

  /// Hive renvoie des `Map<dynamic, dynamic>` : on accepte donc `Map` brut.
  factory Track.fromMap(Map<dynamic, dynamic> map) => Track(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? '',
        artist: (map['artist'] as String?) ?? '',
        album: map['album'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        duration: map['durationMs'] is int
            ? Duration(milliseconds: map['durationMs'] as int)
            : null,
      );

  /// Version haute résolution de la pochette (les miniatures Google acceptent
  /// un suffixe de taille "=wNNN-hNNN"). Utilisée uniquement sur l'écran
  /// Now Playing pour ne pas télécharger de grosses images partout.
  String? artworkUrl({int size = 544}) {
    final url = thumbnailUrl;
    if (url == null) return null;
    final googleSized = RegExp(r'=w\d+-h\d+[^/]*$');
    if (googleSized.hasMatch(url)) {
      return url.replaceFirst(googleSized, '=w$size-h$size-l90-rj');
    }
    return url;
  }

  @override
  bool operator ==(Object other) => other is Track && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Track($id, $title — $artist)';
}
