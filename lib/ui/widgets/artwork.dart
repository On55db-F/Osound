// =============================================================================
// Album artwork with disk cache (flutter_cache_manager through
// cached_network_image) and decoding at display size.
//
// `memCacheWidth`: the image is decoded at the size actually displayed,
// not its original size => less RAM, less GPU/CPU work.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';

/// Disk cache for artwork. The default one keeps only 200 images, so a
/// library bigger than that downloaded thumbnails again and again.
/// Thumbnails weigh ~10 KB: 2000 of them is ~20 MB, kept 60 days.
final artworkCacheManager = CacheManager(Config(
  'osoundArtwork',
  stalePeriod: const Duration(days: 60),
  maxNrOfCacheObjects: 2000,
));

class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.url,
    required this.size,
    this.radius = 6,
  });

  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();
    final placeholder = _Placeholder(size: size);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? placeholder
            : CachedNetworkImage(
                imageUrl: url!,
                cacheManager: artworkCacheManager,
                memCacheWidth: cacheSize,
                memCacheHeight: cacheSize,
                fit: BoxFit.cover,
                fadeInDuration: context.motion(Motion.short),
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.surfaceContainerHighest,
      child: Icon(Icons.music_note_rounded, size: size * 0.4, color: context.muted(0.24)),
    );
  }
}
