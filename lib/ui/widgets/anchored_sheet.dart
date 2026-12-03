// =============================================================================
// Bottom sheets that open from the button that was tapped.
//
// The sheet still slides up from the bottom (where the thumb is), and also
// grows out of the tapped button: the eye follows where the menu came from.
// One short run on open and close, driven by the sheet's own route
// animation (no extra controller). With reduced motion the sheet appears
// at once.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';

Future<T?> showAnchoredSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  BuildContext? anchor,
  bool useRootNavigator = false,
  bool isScrollControlled = false,
  bool showDragHandle = true,
}) {
  final origin = _originOf(anchor);
  final reduce = context.reduceMotion;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    sheetAnimationStyle: reduce ? AnimationStyle.noAnimation : null,
    builder: (sheetContext) => origin == null || reduce
        ? builder(sheetContext)
        : _GrowFrom(origin: origin, child: builder(sheetContext)),
  );
}

/// Where the button sits on screen, as an alignment (-1..1 on each axis).
Alignment? _originOf(BuildContext? anchor) {
  final box = anchor?.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  final screen = MediaQuery.sizeOf(anchor!);
  if (screen.isEmpty) return null;
  final center = box.localToGlobal(box.size.center(Offset.zero));
  return Alignment(
    (center.dx / screen.width * 2 - 1).clamp(-1.0, 1.0),
    // The sheet is at the bottom: a button above it maps to its top edge.
    -1,
  );
}

class _GrowFrom extends StatelessWidget {
  const _GrowFrom({required this.origin, required this.child});

  final Alignment origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null) return child;
    final curved = CurvedAnimation(parent: animation, curve: Motion.curve);
    return ScaleTransition(
      alignment: origin,
      scale: Tween(begin: 0.85, end: 1.0).animate(curved),
      child: FadeTransition(
        opacity: Tween(begin: 0.4, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}
