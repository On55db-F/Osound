// =============================================================================
// Dominant color of an artwork, for the player's dynamic background.
//
// Perf: the image is decoded at 64×64 only (ResizeImage) before extracting
// colors, starting from the thumbnail already in the disk cache.
// Cost: a few milliseconds, once per track.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/widgets/artwork.dart';

final artworkColorProvider =
    FutureProvider.autoDispose.family<Color, String>((ref, url) async {
  final scheme = await ColorScheme.fromImageProvider(
    provider: ResizeImage(CachedNetworkImageProvider(url, cacheManager: artworkCacheManager), width: 64, height: 64),
    brightness: Brightness.dark,
  );
  return scheme.primaryContainer;
});

/// A bright, readable color from an artwork, for the "follows the song"
/// theme's accent. Same small decode as [artworkColorProvider]; kept while
/// the song plays (the theme reads it).
final artworkAccentProvider =
    FutureProvider.autoDispose.family<Color, String>((ref, url) async {
  final scheme = await ColorScheme.fromImageProvider(
    provider: ResizeImage(CachedNetworkImageProvider(url, cacheManager: artworkCacheManager), width: 64, height: 64),
    brightness: Brightness.dark,
  );
  return scheme.primary;
});
