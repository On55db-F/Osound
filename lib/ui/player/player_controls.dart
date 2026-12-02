// =============================================================================
// Contrôles de lecture et barre de progression.
//
// Chaque bouton est un petit ConsumerWidget qui ne regarde QUE sa propre
// donnée (select) : appuyer sur "aléatoire" ne reconstruit pas le bouton
// play, et la position (10 fois/s max) ne reconstruit que la SeekBar.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../providers/player_providers.dart';

// -----------------------------------------------------------------------------
// Barre de progression interactive
// -----------------------------------------------------------------------------

class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({super.key});

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  /// Valeur pendant le glissement : on n'envoie le seek qu'au relâchement
  /// (un seul seek réseau au lieu de dizaines).
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final duration = ref.watch(durationProvider);
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final buffered = ref.watch(bufferedPositionProvider).value ?? Duration.zero;

    final maxMs = duration.inMilliseconds.toDouble();
    final hasDuration = maxMs > 0;
    final value = (_dragValue ?? position.inMilliseconds.toDouble())
        .clamp(0.0, hasDuration ? maxMs : 1.0);
    final bufferedValue = hasDuration
        ? (buffered.inMilliseconds / maxMs).clamp(0.0, 1.0)
        : 0.0;

    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: Colors.white60, fontFeatures: const [FontFeature.tabularFigures()]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Tampon (pré-chargé) en arrière-plan de la piste.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: bufferedValue,
                  minHeight: 3,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(Colors.white24),
                ),
              ),
            ),
            Slider(
              value: value,
              max: hasDuration ? maxMs : 1.0,
              inactiveColor: Colors.transparent,
              onChanged: hasDuration ? (v) => setState(() => _dragValue = v) : null,
              onChangeEnd: hasDuration
                  ? (v) {
                      ref.read(playerControllerProvider).seek(Duration(milliseconds: v.round()));
                      setState(() => _dragValue = null);
                    }
                  : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(Duration(milliseconds: value.round())), style: labelStyle),
              Text(hasDuration ? formatDuration(duration) : '--:--', style: labelStyle),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Boutons
// -----------------------------------------------------------------------------

class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key, this.size = 72, this.filled = true});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(isPlayingProvider);
    final loading = ref.watch(isLoadingProvider);
    final controller = ref.read(playerControllerProvider);

    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: loading && !playing
          ? SizedBox(
              key: const ValueKey('loading'),
              width: size * 0.4,
              height: size * 0.4,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: filled ? Colors.black : Colors.white,
              ),
            )
          : Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              key: ValueKey(playing),
              size: size * 0.55,
              color: filled ? Colors.black : Colors.white,
            ),
    );

    if (!filled) {
      return IconButton(
        onPressed: controller.togglePlay,
        icon: icon,
        tooltip: playing ? 'Pause' : 'Lecture',
      );
    }

    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Lecture',
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: controller.togglePlay,
          child: SizedBox.square(dimension: size, child: Center(child: icon)),
        ),
      ),
    );
  }
}

class ShuffleButton extends ConsumerWidget {
  const ShuffleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(shuffleModeProvider) != AudioServiceShuffleMode.none;
    return IconButton(
      tooltip: 'Aléatoire',
      onPressed: ref.read(playerControllerProvider).toggleShuffle,
      icon: Icon(Icons.shuffle_rounded, color: on ? OsoundTheme.accent : Colors.white70),
    );
  }
}

class RepeatButton extends ConsumerWidget {
  const RepeatButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(repeatModeProvider);
    final active = mode != AudioServiceRepeatMode.none;
    return IconButton(
      tooltip: 'Répéter',
      onPressed: ref.read(playerControllerProvider).cycleRepeat,
      icon: Icon(
        mode == AudioServiceRepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
        color: active ? OsoundTheme.accent : Colors.white70,
      ),
    );
  }
}

/// Ligne complète : aléatoire, précédent, play/pause, suivant, répéter.
class PlayerControlsRow extends ConsumerWidget {
  const PlayerControlsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // read (pas watch) : ce widget n'a besoin d'aucune donnée réactive.
    final controller = ref.read(playerControllerProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const ShuffleButton(),
        IconButton(
          iconSize: 40,
          tooltip: 'Précédent',
          onPressed: controller.previous,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        const PlayPauseButton(),
        IconButton(
          iconSize: 40,
          tooltip: 'Suivant',
          onPressed: controller.next,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        const RepeatButton(),
      ],
    );
  }
}
