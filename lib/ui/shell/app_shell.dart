// =============================================================================
// App shell: 4 tabs (Home, Search, Library, Settings), each with its own
// nested Navigator, + persistent mini-player + navigation bar.
//
// Nested Navigators let a playlist open WITHOUT hiding the mini-player
// (like Spotify). The full-screen player, on the other hand, opens on the
// root Navigator and covers everything.
//
// Navigation:
//  - tap a tab in the bar, or swipe left / right between tabs (only on a
//    tab's first screen: inside a sub-screen, sideways gestures belong to
//    its sliders and lists);
//  - tap the current tab: back to its first screen, then to the top of
//    its list;
//  - each tab keeps its state and scroll position.
//
// Battery: the PageView only builds the tab on screen (and its neighbor
// during a swipe). Visited tabs are kept alive but not rebuilt while hidden,
// and their animations stop ticking (TickerMode). A tap on a far tab jumps
// straight there with a short fade instead of sliding through the tabs in
// between. Nothing here uses the network.
//
// Less intrusive: a new version found at startup is offered in a small
// message with a "View" button instead of a popup over the app.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../data/update/update_models.dart';
import '../../data/update/update_service.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/player_providers.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../player/diagnostics_sheet.dart';
import '../player/mini_player.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../update/update_dialog.dart';
import 'tab_scroll.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  static const _tabCount = 4;

  int _index = 0;

  final _navigatorKeys = List.generate(_tabCount, (_) => GlobalKey<NavigatorState>());
  final _scrollControllers = List.generate(_tabCount, (_) => ScrollController());
  late final _pages = PageController();

  /// Screens open in each tab, the tab's first screen included.
  final _depth = List.filled(_tabCount, 1);
  late final _observers = List.generate(
    _tabCount,
    (i) => _DepthObserver((depth) {
      if (_depth[i] == depth) return;
      // Called during navigation: update after the current frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _depth[i] = depth);
      });
    }),
  );

  static const _roots = <Widget>[
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    SettingsScreen(),
  ];

  /// Fade-in of the tab opened from the bar (idle at 1 the rest of the time).
  late final AnimationController _tabFade =
      AnimationController(vsync: this, duration: Motion.short, value: 1);
  late final Animation<double> _tabOpacity =
      CurvedAnimation(parent: _tabFade, curve: Motion.curve);

  @override
  void dispose() {
    _tabFade.dispose();
    _pages.dispose();
    for (final c in _scrollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startupUpdate());
  }

  /// Once per launch, after the first screen is shown: clean up after a
  /// previous update, then check the official releases (not in manual mode).
  /// Never repeated while the app is running.
  Future<void> _startupUpdate() async {
    final updater = ref.read(updateServiceProvider);
    final updatedTo = await updater.onLaunch();
    if (updatedTo != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.updatedTo(updatedTo.toString()))),
      );
    }
    // Let the app settle first: startup stays as fast as before.
    await Future<void>.delayed(const Duration(seconds: 3));
    await _remindRenewal(updater);
    final release = await updater.checkAtStartup();
    if (release != null && mounted) {
      // A small message, not a popup: the user decides when to look.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.updateAvailable(release.version.toString())),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: context.l10n.actionView,
            onPressed: () {
              if (mounted) showUpdateDialog(context, release, fromStartup: true);
            },
          ),
        ),
      );
    }
  }

  /// iOS: the signature made by SideStore lasts 7 days with a free Apple ID.
  /// SideStore renews it on its own; if that didn't happen (VPN off, phone
  /// off…), remind the user before iOS refuses to open the app.
  Future<void> _remindRenewal(UpdateService updater) async {
    final expiry = await updater.signatureExpiry();
    if (expiry == null || !mounted) return;
    final now = DateTime.now();
    if (!needsRenewal(expiry, now)) return;
    final l = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(expiry.isBefore(now)
            ? l.signatureExpired
            : l.signatureExpiresIn(renewalDelayLabel(expiry, now, l))),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: l.actionRenew,
          onPressed: () => updater.openSideStore(),
        ),
      ),
    );
  }

  void _select(int i) {
    if (i == _index) {
      _backToTop(i);
      return;
    }
    setState(() => _index = i);
    _pages.jumpToPage(i);
    if (context.reduceMotion) {
      _tabFade.value = 1;
    } else {
      _tabFade.forward(from: 0.35);
    }
  }

  /// Re-tap on the active tab: back to the tab's first screen, or when
  /// already there, back to the top of its list.
  void _backToTop(int i) {
    if (_depth[i] > 1) {
      _navigatorKeys[i].currentState?.popUntil((r) => r.isFirst);
      return;
    }
    final scroll = _scrollControllers[i];
    if (!scroll.hasClients || scroll.offset <= 0) return;
    if (context.reduceMotion) {
      scroll.jumpTo(0);
    } else {
      scroll.animateTo(0, duration: Motion.medium, curve: Motion.curve);
    }
  }

  /// A swipe settled on another tab.
  void _onPageChanged(int i) {
    if (i != _index) setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    // Playback errors -> SnackBar (listen: no rebuild).
    ref.listen(playerErrorProvider, (_, next) {
      final message = next.value;
      if (message == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: context.l10n.actionDetails,
            onPressed: () => showDiagnosticsSheet(context),
          ),
        ));
    });

    final l = context.l10n;
    // The Android back button pops the tab's Navigator first.
    return NavigatorPopHandler(
      onPopWithResult: (_) => _navigatorKeys[_index].currentState?.maybePop(),
      child: Scaffold(
        body: PageView.builder(
          controller: _pages,
          itemCount: _tabCount,
          onPageChanged: _onPageChanged,
          // Swipe between tabs only from a tab's first screen.
          physics: _depth[_index] > 1 ? const NeverScrollableScrollPhysics() : null,
          itemBuilder: (context, i) => _KeepAlive(
            // Hidden tabs keep their state but their animations
            // (spinners, transitions) stop ticking: no frames are
            // computed for what isn't on screen.
            child: TickerMode(
              enabled: i == _index,
              child: FadeTransition(
                opacity: i == _index ? _tabOpacity : kAlwaysCompleteAnimation,
                child: TabScroll(
                  controller: _scrollControllers[i],
                  child: Navigator(
                    key: _navigatorKeys[i],
                    observers: [_observers[i]],
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => _roots[i],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: l.tabHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.search_rounded),
                  label: l.tabSearch,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.library_music_outlined),
                  selectedIcon: const Icon(Icons.library_music_rounded),
                  label: l.tabLibrary,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: l.settingsTitle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps a visited tab (its state, scroll position, open screens) when it
/// leaves the screen. It is not rebuilt while hidden.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Counts the screens open in a tab's Navigator.
class _DepthObserver extends NavigatorObserver {
  _DepthObserver(this.onChanged);

  final void Function(int depth) onChanged;
  int _depth = 0;

  void _set(int depth) {
    _depth = depth < 1 ? 1 : depth;
    onChanged(_depth);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _set(_depth + 1);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _set(_depth - 1);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _set(_depth - 1);
  }
}
