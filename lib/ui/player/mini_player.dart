// =============================================================================
// Persistent mini-player, docked above the navigation bar.
//
//  - tap or swipe up: opens the full-screen player;
//  - horizontal swipe: the card follows the finger, next / previous track;
//  - repeat (off -> all -> one) and play/pause buttons;
//  - thin progress bar at the bottom (the only sub-widget that follows the
//    position).
// Invisible (zero size) as long as no track is loaded; slides open when the
// first track starts. On a track change the texts cross-fade.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../providers/artwork_color_provider.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import 'now_playing_screen.dart';
import 'player_controls.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  static const height = 60.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    return AnimatedSize(
      duration: context.motion(Motion.medium),
      curve: Motion.curve,
      child: track == null
          ? const SizedBox(width: double.infinity)
          : _SwipeToSkip(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                child: _MiniPlayerCard(
                  artUrl: track.thumbnailUrl,
                  title: track.title,
                  artist: track.artist,
                ),
              ),
            ),
    );
  }
}

/// Tap or swipe up: full player. Sideways: the card follows the finger, and
/// past a third of its width (or with a quick flick) changes track; then it
/// slides back into place. Only a Transform moves during the drag: the
/// card's content is not rebuilt.
class _SwipeToSkip extends ConsumerStatefulWidget {
  const _SwipeToSkip({required this.child});

  final Widget child;

  @override
  ConsumerState<_SwipeToSkip> createState() => _SwipeToSkipState();
}

class _SwipeToSkipState extends ConsumerState<_SwipeToSkip>
    with SingleTickerProviderStateMixin {
  /// Horizontal offset of the card, in pixels (0 at rest).
  final _dx = ValueNotifier<double>(0);
  late final AnimationController _settle =
      AnimationController(vsync: this, duration: Motion.short)
        ..addListener(() => _dx.value = _settleFrom * (1 - _settle.value));
  double _settleFrom = 0;

  @override
  void dispose() {
    _settle.dispose();
    _dx.dispose();
    super.dispose();
  }

  void _openPlayer() =>
      Navigator.of(context, rootNavigator: true).push(NowPlayingScreen.route(context));

  void _onDragEnd(DragEndDetails d) {
    final width = context.size?.width ?? 1;
    final v = d.primaryVelocity ?? 0;
    final dx = _dx.value;
    final controller = ref.read(playerControllerProvider);
    if (dx < -width / 3 || v < -300) controller.next();
    if (dx > width / 3 || v > 300) controller.previous();
    // Back into place, the new title cross-fades in.
    if (context.reduceMotion || dx == 0) {
      _dx.value = 0;
    } else {
      _settleFrom = dx;
      _settle.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openPlayer,
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) < -250) _openPlayer();
      },
      onHorizontalDragStart: (_) => _settle.stop(),
      onHorizontalDragUpdate: (d) => _dx.value += d.delta.dx,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: () => _dx.value = 0,
      child: ValueListenableBuilder<double>(
        valueListenable: _dx,
        child: widget.child,
        builder: (context, dx, child) => dx == 0
            ? child!
            : Transform.translate(
                offset: Offset(dx, 0),
                child: Opacity(
                  opacity: (1 - dx.abs() / 400).clamp(0.4, 1.0),
                  child: child,
                ),
              ),
      ),
    );
  }
}

class _MiniPlayerCard extends ConsumerWidget {
  const _MiniPlayerCard({
    required this.artUrl,
    required this.title,
    required this.artist,
  });

  final String? artUrl;
  final String title;
  final String artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = artUrl == null
        ? OsoundTheme.surface
        : ref.watch(artworkColorProvider(artUrl!)).value ?? OsoundTheme.surface;

    return AnimatedContainer(
      duration: context.motion(Motion.color),
      height: MiniPlayer.height,
      decoration: BoxDecoration(
        // Darkened color to keep good contrast with the text.
        color: Color.lerp(color, Colors.black, 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Hero(
                  tag: NowPlayingScreen.artworkHeroTag,
                  child: Artwork(url: artUrl, size: 44, radius: 4),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: context.motion(Motion.short),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.centerLeft,
                      children: [...previous, ?current],
                    ),
                    child: Column(
                      key: ValueKey(title + artist),
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                // Repeat right in the mini player: no need to open the
                // full player for it.
                const RepeatButton(size: 22),
                const PlayPauseButton(size: 44, filled: false),
              ],
            ),
          ),
          const Positioned(left: 8, right: 8, bottom: 0, child: _MiniProgress()),
        ],
      ),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duration = ref.watch(durationProvider).inMilliseconds;
    final position = ref.watch(positionProvider).value?.inMilliseconds ?? 0;
    final value = duration > 0 ? (position / duration).clamp(0.0, 1.0) : 0.0;
    return LinearProgressIndicator(
      value: value,
      minHeight: 2,
      backgroundColor: Colors.white12,
      valueColor: const AlwaysStoppedAnimation(Colors.white),
    );
  }
}
