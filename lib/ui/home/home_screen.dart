// =============================================================================
// Home screen: greeting, "Recently played" (horizontal carousel),
// "Recommendations" (radio based on the last play), "Your favorites".
// Pull down to refresh the recommendations.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/track.dart';
import '../../l10n/l10n.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import '../widgets/async_view.dart';
import '../settings/settings_screen.dart';
import '../widgets/track_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    if (h < 5) return l.greetingNight;
    if (h < 18) return l.greetingDay;
    return l.greetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(recommendationsProvider.future),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            title: Text(_greeting(l), style: Theme.of(context).textTheme.headlineSmall),
            actions: [
              IconButton(
                tooltip: l.settingsTitle,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          const SliverToBoxAdapter(child: _RecentsSection()),
          _SectionTitle(l.recommendations),
          const _RecommendationsList(),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Recents: horizontal carousel of artworks
// -----------------------------------------------------------------------------

class _RecentsSection extends ConsumerWidget {
  const _RecentsSection();

  static const _cardSize = 136.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(recentsProvider).value ?? const <Track>[];
    if (recents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          context.l10n.homeEmpty,
          style: const TextStyle(color: Colors.white60),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(context.l10n.recentlyPlayed, style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: _cardSize + 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recents.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _TrackCard(
              track: recents[i],
              size: _cardSize,
              onTap: () => ref
                  .read(playerControllerProvider)
                  .playTracks(recents, startIndex: i),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({required this.track, required this.size, required this.onTap});

  final Track track;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Artwork(url: track.thumbnailUrl, size: size, radius: 6),
            const SizedBox(height: 6),
            Text(track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Recommendations: track list
// -----------------------------------------------------------------------------

class _RecommendationsList extends ConsumerWidget {
  const _RecommendationsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(recommendationsProvider);
    return value.when(
      skipLoadingOnRefresh: true,
      data: (tracks) => SliverList.builder(
        itemCount: tracks.length,
        itemBuilder: (context, i) => TrackTile(
          track: tracks[i],
          onTap: () => ref.read(playerControllerProvider).playTracks(tracks, startIndex: i),
        ),
      ),
      loading: () => const SliverToBoxAdapter(
        child: SizedBox(height: 160, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: AsyncView<void>(
          value: AsyncError(e, StackTrace.empty),
          data: (_) => const SizedBox.shrink(),
          onRetry: () => ref.invalidate(recommendationsProvider),
        ),
      ),
    );
  }
}
