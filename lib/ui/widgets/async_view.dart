// =============================================================================
// Generic AsyncValue display: loading, error (with a "Retry"
// button), data. Going from one state to another cross-fades (one short
// fade, instant with reduced motion); a refresh keeps the data on screen.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';

class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loadingHeight = 160,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final double loadingHeight;

  @override
  Widget build(BuildContext context) {
    var state = 'data';
    final child = value.when(
      // Keep the previous data during a refresh.
      skipLoadingOnRefresh: true,
      data: data,
      loading: () {
        state = 'loading';
        return SizedBox(
          height: loadingHeight,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      error: (error, _) {
        state = 'error';
        return ErrorMessage(message: userMessageFor(error), onRetry: onRetry);
      },
    );
    return AnimatedSwitcher(
      duration: context.motion(Motion.short),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, color: context.muted(0.38), size: 36),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.muted(0.70))),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ],
      ),
    );
  }
}
