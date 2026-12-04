// =============================================================================
// Full-screen player ("Now Playing").
//
//  - animated gradient background from the artwork's dominant color;
//  - artwork in a Hero from the mini-player, which "breathes" (shrinks
//    slightly) when paused;
//  - interactive progress bar, controls, add to playlist, favorite, queue;
//  - swipe down to close (the screen follows the finger).
//
// Battery/GPU choice: no BackdropFilter (full-screen blur is expensive on
// every frame); a simple animated gradient looks close for a
// fraction of the cost.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../l10n/l10n.dart';
import '../../providers/artwork_color_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import '../widgets/one_shot.dart';
import '../widgets/track_tile.dart';
import 'diagnostics_sheet.dart';
import 'player_controls.dart';
import 'queue_sheet.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  static const artworkHeroTag = 'now-playing-artwork';

  /// "Slide up from the bottom" transition, like streaming players. With
  /// reduced motion the player simply appears.
  static Route<void> route(BuildContext context) {
    final reduce = context.reduceMotion;
    return PageRouteBuilder<void>(
      transitionDuration: reduce ? Duration.zero : const Duration(milliseconds: 320),
      reverseTransitionDuration: reduce ? Duration.zero : const Duration(milliseconds: 260),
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Theme(
        // The player keeps its dark look whatever the theme.
        data: playerTheme(context),
        child: Builder(builder: (context) => _build(context, ref)),
      );

  Widget _build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    if (track == null) {
      // The queue was emptied while the screen was open.
      return Scaffold(body: Center(child: Text(context.l10n.nothingPlaying)));
    }

    return Scaffold(
      body: _DragToClose(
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

/// Swipe down to close: the player follows the finger, closes past a
/// quarter of the screen (or with a quick flick down), otherwise slides back
/// up. Only a Transform moves during the drag: nothing is rebuilt.
class _DragToClose extends StatefulWidget {
  const _DragToClose({required this.child});

  final Widget child;

  @override
  State<_DragToClose> createState() => _DragToCloseState();
}

class _DragToCloseState extends State<_DragToClose> with SingleTickerProviderStateMixin {
  final _dy = ValueNotifier<double>(0);
  late final AnimationController _settle =
      AnimationController(vsync: this, duration: Motion.short)
        ..addListener(() => _dy.value = _settleFrom * (1 - _settle.value));
  double _settleFrom = 0;
  bool _closing = false;

  @override
  void dispose() {
    _settle.dispose();
    _dy.dispose();
    super.dispose();
  }

  void _onEnd(DragEndDetails d) {
    final height = context.size?.height ?? 1;
    if (_dy.value > height / 4 || (d.primaryVelocity ?? 0) > 700) {
      // The route's own closing slide takes it from here.
      _closing = true;
      Navigator.of(context).maybePop();
      return;
    }
    if (context.reduceMotion || _dy.value == 0) {
      _dy.value = 0;
    } else {
      _settleFrom = _dy.value;
      _settle.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragStart: (_) => _settle.stop(),
      onVerticalDragUpdate: (d) {
        if (!_closing) _dy.value = (_dy.value + d.delta.dy).clamp(0.0, double.infinity);
      },
      onVerticalDragEnd: _onEnd,
      onVerticalDragCancel: () => _dy.value = 0,
      child: ValueListenableBuilder<double>(
        valueListenable: _dy,
        child: widget.child,
        builder: (context, dy, child) =>
            dy == 0 ? child! : Transform.translate(offset: Offset(0, dy), child: child),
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

    // Smooth transition between two artwork colors.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: context.motion(const Duration(milliseconds: 600)),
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
        // Same width as the 2 buttons on the right: title properly centered.
        const SizedBox(width: 48),
        IconButton(
          tooltip: context.l10n.close,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            context.l10n.nowPlaying,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700),
          ),
        ),
        Builder(
          builder: (button) => IconButton(
            tooltip: context.l10n.playbackDiagnostics,
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => showDiagnosticsSheet(context, anchor: button),
          ),
        ),
        Builder(
          builder: (button) => IconButton(
            tooltip: context.l10n.queue,
            icon: const Icon(Icons.queue_music_rounded),
            onPressed: () => showQueueSheet(context, anchor: button),
          ),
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
      duration: context.motion(const Duration(milliseconds: 350)),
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
          // AnimatedSwitcher: cross-fade between two artworks on track change.
          child: AnimatedSwitcher(
            duration: context.motion(Motion.medium),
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
          // Same "save to which playlist?" sheet as the track menu and the
          // mini player's long press on the heart.
          IconButton(
            tooltip: context.l10n.addToPlaylist,
            onPressed: () => showAddToPlaylistSheet(context, ref, track),
            icon: const Icon(Icons.playlist_add_rounded, color: Colors.white),
          ),
          IconButton(
            tooltip: isFavorite ? context.l10n.removeFromFavorites : context.l10n.addToFavorites,
            onPressed: () => ref.read(libraryRepositoryProvider).toggleFavorite(track),
            // The heart pops once when liked.
            icon: OneShotOnChange<bool>(
              value: isFavorite,
              when: (_, liked) => liked,
              builder: popTransform,
              child: AnimatedSwitcher(
                duration: context.motion(Motion.short),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  key: ValueKey(isFavorite),
                  color: isFavorite ? context.accent : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
