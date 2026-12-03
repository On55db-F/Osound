// =============================================================================
// Playback controls and progress bar.
//
// Each button is a small ConsumerWidget that watches ONLY its own data
// (select): tapping "shuffle" doesn't rebuild the play button, and the
// position (10 times/s max) only rebuilds the SeekBar.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../providers/player_providers.dart';
import '../widgets/one_shot.dart';

// -----------------------------------------------------------------------------
// Interactive progress bar
// -----------------------------------------------------------------------------

class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({super.key});

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  /// Value while dragging: the seek is only sent on release
  /// (a single network seek instead of dozens).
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
            // Buffer (preloaded) behind the track.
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
// Buttons
// -----------------------------------------------------------------------------

class PlayPauseButton extends ConsumerStatefulWidget {
  const PlayPauseButton({super.key, this.size = 72, this.filled = true});

  final double size;
  final bool filled;

  @override
  ConsumerState<PlayPauseButton> createState() => _PlayPauseButtonState();
}

/// Play and pause morph into each other (Flutter's built-in animated icon,
/// no asset): one short run per change, then the controller is idle.
class _PlayPauseButtonState extends ConsumerState<PlayPauseButton>
    with SingleTickerProviderStateMixin {
  late bool _playing = ref.read(isPlayingProvider);
  late final AnimationController _morph =
      AnimationController(vsync: this, duration: Motion.short, value: _playing ? 1 : 0);

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = ref.watch(isPlayingProvider);
    final loading = ref.watch(isLoadingProvider);
    final controller = ref.read(playerControllerProvider);
    final size = widget.size;
    final filled = widget.filled;

    if (playing != _playing) {
      _playing = playing;
      if (context.reduceMotion) {
        _morph.value = playing ? 1 : 0;
      } else if (playing) {
        _morph.forward();
      } else {
        _morph.reverse();
      }
    }

    final color = filled ? Colors.black : Colors.white;
    final icon = AnimatedSwitcher(
      duration: context.motion(Motion.short),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: loading && !playing
          ? SizedBox(
              key: const ValueKey('loading'),
              width: size * 0.4,
              height: size * 0.4,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
            )
          : AnimatedIcon(
              key: const ValueKey('icon'),
              icon: AnimatedIcons.play_pause,
              progress: _morph,
              size: size * 0.55,
              color: color,
            ),
    );

    if (!filled) {
      return IconButton(
        onPressed: controller.togglePlay,
        icon: icon,
        tooltip: playing ? context.l10n.pause : context.l10n.play,
      );
    }

    return Semantics(
      button: true,
      label: playing ? context.l10n.pause : context.l10n.play,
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
      tooltip: context.l10n.shuffle,
      onPressed: ref.read(playerControllerProvider).toggleShuffle,
      // The two arrows squeeze together and cross over (a vertical flip
      // through flat), once per change.
      icon: OneShotOnChange(
        value: on,
        duration: Motion.medium,
        builder: crossOverTransform,
        child: Icon(Icons.shuffle_rounded, color: on ? OsoundTheme.accent : Colors.white70),
      ),
    );
  }
}

class RepeatButton extends ConsumerStatefulWidget {
  const RepeatButton({super.key, this.size});

  /// Icon size (null: the IconButton default).
  final double? size;

  @override
  ConsumerState<RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends ConsumerState<RepeatButton> {
  /// Full turns done so far: +1 each time repeat is turned on.
  int _turns = 0;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(repeatModeProvider);
    ref.listen(repeatModeProvider, (previous, next) {
      if (previous == AudioServiceRepeatMode.none && next != AudioServiceRepeatMode.none) {
        setState(() => _turns++);
      }
    });
    final active = mode != AudioServiceRepeatMode.none;
    final l = context.l10n;
    final one = mode == AudioServiceRepeatMode.one;
    return IconButton(
      tooltip: switch (mode) {
        AudioServiceRepeatMode.none => l.repeatOff,
        AudioServiceRepeatMode.one => l.repeatOne,
        _ => l.repeatAll,
      },
      iconSize: widget.size,
      onPressed: ref.read(playerControllerProvider).cycleRepeat,
      // The arrows turn once around when repeat is turned on.
      icon: AnimatedRotation(
        turns: _turns.toDouble(),
        duration: context.motion(Motion.medium),
        curve: Motion.curve,
        child: AnimatedSwitcher(
          duration: context.motion(Motion.short),
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
          child: Icon(
            one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
            key: ValueKey(one),
            size: widget.size,
            color: active ? OsoundTheme.accent : Colors.white70,
          ),
        ),
      ),
    );
  }
}

/// Full row: shuffle, previous, play/pause, next, repeat.
class PlayerControlsRow extends ConsumerWidget {
  const PlayerControlsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // read (not watch): this widget needs no reactive data.
    final controller = ref.read(playerControllerProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const ShuffleButton(),
        IconButton(
          iconSize: 40,
          tooltip: context.l10n.previous,
          onPressed: controller.previous,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        const PlayPauseButton(),
        IconButton(
          iconSize: 40,
          tooltip: context.l10n.next,
          onPressed: controller.next,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        const RepeatButton(),
      ],
    );
  }
}
