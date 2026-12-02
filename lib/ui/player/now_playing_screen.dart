// =============================================================================
// Lecteur plein écran ("Now Playing").
//
//  - fond en dégradé animé à partir de la couleur dominante de la pochette ;
//  - pochette en Hero depuis le mini-lecteur, qui "respire" (se réduit
//    légèrement) en pause ;
//  - barre de progression interactive, contrôles, favori, file d'attente ;
//  - glisser vers le bas pour fermer.
//
// Choix batterie/GPU : pas de BackdropFilter (flou plein écran coûteux à
// chaque image) ; un simple dégradé animé donne un rendu proche pour une
// fraction du coût.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../providers/artwork_color_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import 'diagnostics_sheet.dart';
import 'player_controls.dart';
import 'queue_sheet.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  static const artworkHeroTag = 'now-playing-artwork';

  /// Transition "glisse depuis le bas", comme les lecteurs de streaming.
  static Route<void> route() => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => const NowPlayingScreen(),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    if (track == null) {
      // La file a été vidée pendant que l'écran était ouvert.
      return const Scaffold(body: Center(child: Text('Aucune lecture en cours')));
    }

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            _DynamicBackground(artUrl: track.thumbnailUrl),
            SafeArea(
              child: LayoutBuilder(builder: (context, constraints) {
                final artSize = (constraints.maxWidth - 48)
                    .clamp(120.0, constraints.maxHeight * 0.45);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      const _Header(),
                      const Spacer(),
                      _AnimatedArtwork(track: track, size: artSize),
                      const Spacer(),
                      _TitleRow(track: track),
                      const PlaybackStatusLine(),
                      const SeekBar(),
                      const SizedBox(height: 4),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: PlayerControlsRow(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DynamicBackground extends ConsumerWidget {
  const _DynamicBackground({required this.artUrl});

  final String? artUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = artUrl == null
        ? OsoundTheme.surface
        : ref.watch(artworkColorProvider(artUrl!)).value ?? OsoundTheme.surface;

    // Transition douce entre deux couleurs de pochette.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, color, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color ?? OsoundTheme.surface, OsoundTheme.background],
            stops: const [0.0, 0.85],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        // Même largeur que les 2 boutons de droite : titre bien centré.
        const SizedBox(width: 48),
        IconButton(
          tooltip: 'Fermer',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const Expanded(
          child: Text(
            'EN LECTURE',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: 'Diagnostic de lecture',
          icon: const Icon(Icons.bug_report_outlined),
          onPressed: () => showDiagnosticsSheet(context),
        ),
        IconButton(
          tooltip: 'File d\'attente',
          icon: const Icon(Icons.queue_music_rounded),
          onPressed: () => showQueueSheet(context),
        ),
      ],
    );
  }
}

class _AnimatedArtwork extends ConsumerWidget {
  const _AnimatedArtwork({required this.track, required this.size});

  final Track track;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(isPlayingProvider);
    return AnimatedScale(
      scale: playing ? 1.0 : 0.88,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      child: Hero(
        tag: NowPlayingScreen.artworkHeroTag,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 12)),
            ],
          ),
          // AnimatedSwitcher : fondu entre deux pochettes au changement de piste.
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Artwork(
              key: ValueKey(track.id),
              url: track.artworkUrl(),
              size: size,
              radius: 8,
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const _TitleRow({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(isFavoriteProvider(track.id));
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () => ref.read(libraryRepositoryProvider).toggleFavorite(track),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite ? OsoundTheme.accent : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
