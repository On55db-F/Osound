// =============================================================================
// Playback diagnostics: where loading is at, and where it failed.
//
//  - [PlaybackStatusLine]: a line under the title, only visible while
//    loading or after an error; it shows the current step.
//  - [showDiagnosticsSheet]: the full log, with a "Copy" button to paste
//    it into a bug report.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostics.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../providers/player_providers.dart';
import '../widgets/anchored_sheet.dart';

Future<void> showDiagnosticsSheet(BuildContext context, {BuildContext? anchor}) =>
    showAnchoredSheet<void>(
      context: context,
      anchor: anchor,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scrollController) =>
            _DiagnosticsList(scrollController: scrollController),
      ),
    );

class _DiagnosticsList extends StatelessWidget {
  const _DiagnosticsList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          height: 1.35,
        );
    final l = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(l.playbackDiagnostics,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              TextButton.icon(
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l.copy),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: diag.export()));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.diagnosticsCopied)));
                  }
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l.diagnosticsNote,
            style: TextStyle(color: context.muted(0.60), fontSize: 12),
          ),
        ),
        const Divider(height: 20),
        Expanded(
          child: ValueListenableBuilder<List<DiagnosticEntry>>(
            valueListenable: diag.entries,
            builder: (context, entries, _) {
              if (entries.isEmpty) {
                return Center(child: Text(l.diagnosticsEmpty));
              }
              // Newest at the top.
              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final e = entries[entries.length - 1 - i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${e.timeLabel}  ${e.message}',
                      style: mono?.copyWith(
                        color: e.isError ? const Color(0xFFFF8A80) : context.muted(0.70),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Current step, shown only when the track isn't playing yet (loading)
/// or has failed. Tap = full log.
class PlaybackStatusLine extends ConsumerWidget {
  const PlaybackStatusLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(isLoadingProvider);
    final failed = ref.watch(playbackStateProvider
        .select((s) => s.value?.processingState == AudioProcessingState.error));

    if (!loading && !failed) return const SizedBox(height: 20);
    // The log itself is in French (it goes into bug reports): other
    // languages get a short status instead of its last line.
    final l = context.l10n;
    final showLog = Localizations.localeOf(context).languageCode == 'fr';

    return GestureDetector(
      onTap: () => showDiagnosticsSheet(context),
      child: SizedBox(
        height: 20,
        child: ValueListenableBuilder<List<DiagnosticEntry>>(
          valueListenable: diag.entries,
          builder: (context, entries, _) {
            final last = entries.isEmpty ? null : entries.last;
            final text = last == null
                ? l.loading
                : showLog
                    ? last.message
                    : failed || last.isError
                        ? l.playbackFailed
                        : l.loading;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: last?.isError == true ? const Color(0xFFFF8A80) : context.muted(0.60),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
