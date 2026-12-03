// =============================================================================
// Persistent mini-player, docked above the navigation bar.
//
//  - tap or swipe up: opens the full-screen player;
//  - horizontal swipe: next / previous track;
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
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context, rootNavigator: true).push(NowPlayingScreen.route(context)),
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) < -250) {
                  Navigator.of(context, rootNavigator: true).push(NowPlayingScreen.route(context));
                }
              },
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                final controller = ref.read(playerControllerProvider);
                if (v < -300) controller.next();
                if (v > 300) controller.previous();
              },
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
