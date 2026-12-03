// =============================================================================
// Scroll controller of a bottom-bar tab's main list.
//
// The shell owns one controller per tab and hands it down; the tab's root
// screen uses it for its main list. Tapping the current tab in the bottom
// bar then scrolls that list back to the top, and the position survives
// tab switches.
// =============================================================================

import 'package:flutter/widgets.dart';

class TabScroll extends InheritedWidget {
  const TabScroll({super.key, required this.controller, required super.child});

  final ScrollController controller;

  /// The tab's controller, or null outside a tab (tests, pushed screens use
  /// their own).
  static ScrollController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TabScroll>()?.controller;

  @override
  bool updateShouldNotify(TabScroll old) => old.controller != controller;
}
