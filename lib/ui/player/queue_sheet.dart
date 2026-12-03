// =============================================================================
// "Queue" sheet: list of tracks, tap to jump, swipe to
// remove.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../providers/player_providers.dart';
import '../widgets/anchored_sheet.dart';
import '../widgets/artwork.dart';

Future<void> showQueueSheet(BuildContext context, {BuildContext? anchor}) =>
    showAnchoredSheet<void>(
      context: context,
      anchor: anchor,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scrollController) =>
            _QueueList(scrollController: scrollController),
      ),
    );

class _QueueList extends ConsumerWidget {
  const _QueueList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(queueProvider).value ?? const [];
    final current = ref.watch(currentQueueIndexProvider);
    final controller = ref.read(playerControllerProvider);

    if (queue.isEmpty) {
      return Center(child: Text(context.l10n.queueEmpty));
    }

    return ListView.builder(
      controller: scrollController,
      itemCount: queue.length + 1,
      // Known fixed height => scrolling without expensive layout computation.
      itemExtent: 64,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(context.l10n.queue, style: Theme.of(context).textTheme.titleLarge),
          );
        }
        final index = i - 1;
        final item = queue[index];
        final isCurrent = index == current;
        return Dismissible(
          key: ValueKey('${item.id}-$index'),
          direction: isCurrent ? DismissDirection.none : DismissDirection.endToStart,
          background: Container(
            color: Colors.red.shade900,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_outline_rounded),
          ),
          onDismissed: (_) => controller.removeFromQueue(index),
          child: ListTile(
            onTap: () => controller.skipToQueueItem(index),
            leading: Artwork(url: item.artUri?.toString(), size: 44, radius: 4),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isCurrent ? OsoundTheme.accent : null,
              ),
            ),
            subtitle: Text(item.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: isCurrent ? const Icon(Icons.graphic_eq_rounded, color: OsoundTheme.accent) : null,
          ),
        );
      },
    );
  }
}
