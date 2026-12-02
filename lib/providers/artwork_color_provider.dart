// =============================================================================
// Couleur dominante d'une pochette, pour le fond dynamique du lecteur.
//
// Perf : l'image est décodée en 64×64 seulement (ResizeImage) avant
// l'extraction des couleurs, et on part de la miniature déjà en cache disque.
// Coût : quelques millisecondes, une fois par piste.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final artworkColorProvider =
    FutureProvider.autoDispose.family<Color, String>((ref, url) async {
  final scheme = await ColorScheme.fromImageProvider(
    provider: ResizeImage(CachedNetworkImageProvider(url), width: 64, height: 64),
    brightness: Brightness.dark,
  );
  return scheme.primaryContainer;
});
