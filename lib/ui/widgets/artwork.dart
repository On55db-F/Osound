// =============================================================================
// Pochette d'album avec cache disque (flutter_cache_manager via
// cached_network_image) et décodage à la taille d'affichage.
//
// `memCacheWidth` : l'image est décodée à la taille réellement affichée et
// non à sa taille d'origine => moins de RAM, moins de travail GPU/CPU.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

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
                memCacheWidth: cacheSize,
                memCacheHeight: cacheSize,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 150),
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
      color: const Color(0xFF26262C),
      child: Icon(Icons.music_note_rounded, size: size * 0.4, color: Colors.white24),
    );
  }
}
