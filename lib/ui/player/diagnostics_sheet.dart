// =============================================================================
// Diagnostic de lecture : où en est le chargement, et où il a échoué.
//
//  - [PlaybackStatusLine] : une ligne sous le titre, visible seulement
//    pendant un chargement ou après une erreur ; elle affiche l'étape en cours.
//  - [showDiagnosticsSheet] : le journal complet, avec un bouton "Copier"
//    pour le coller dans un rapport de bug.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostics.dart';
import '../../providers/player_providers.dart';

Future<void> showDiagnosticsSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text('Diagnostic de lecture',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              TextButton.icon(
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copier'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: diag.export()));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Diagnostic copié')));
                  }
                },
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Reste sur ton téléphone : rien n\'est enregistré ni envoyé. '
            'Copie-le pour signaler un problème.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ),
        const Divider(height: 20),
        Expanded(
          child: ValueListenableBuilder<List<DiagnosticEntry>>(
            valueListenable: diag.entries,
            builder: (context, entries, _) {
              if (entries.isEmpty) {
                return const Center(child: Text('Rien pour l\'instant. Lance un titre.'));
              }
              // Le plus récent en haut.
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
                        color: e.isError ? const Color(0xFFFF8A80) : Colors.white70,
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

/// Étape en cours, affichée seulement quand le titre ne joue pas encore
/// (chargement) ou a échoué. Tap = journal complet.
class PlaybackStatusLine extends ConsumerWidget {
  const PlaybackStatusLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(isLoadingProvider);
    final failed = ref.watch(playbackStateProvider
        .select((s) => s.value?.processingState == AudioProcessingState.error));

    if (!loading && !failed) return const SizedBox(height: 20);

    return GestureDetector(
      onTap: () => showDiagnosticsSheet(context),
      child: SizedBox(
        height: 20,
        child: ValueListenableBuilder<List<DiagnosticEntry>>(
          valueListenable: diag.entries,
          builder: (context, entries, _) {
            final last = entries.isEmpty ? null : entries.last;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                last == null ? 'Chargement…' : last.message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: last?.isError == true ? const Color(0xFFFF8A80) : Colors.white60,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
