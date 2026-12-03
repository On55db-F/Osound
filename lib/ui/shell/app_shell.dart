// =============================================================================
// App shell: 3 tabs (Home, Search, Library), each with its own nested
// Navigator, + persistent mini-player + navigation
// bar.
//
// Nested Navigators let a playlist open WITHOUT hiding the mini-player
// (like Spotify). The full-screen player, on the other hand, opens on the
// root Navigator and covers everything.
//
// IndexedStack keeps each tab's state (scroll position, ongoing search);
// only tabs already visited are built. Switching tabs fades the new one in
// (one short animation, skipped with reduced motion).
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
import '../update/update_dialog.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  /// Tabs opened at least once (lazy building).
  final _visited = <int>{0};

  final _navigatorKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());

  static const _roots = <Widget>[HomeScreen(), SearchScreen(), LibraryScreen()];

  /// Fade-in of the tab being opened (idle at 1 the rest of the time).
  late final AnimationController _tabFade =
      AnimationController(vsync: this, duration: Motion.short, value: 1);
  late final Animation<double> _tabOpacity =
      CurvedAnimation(parent: _tabFade, curve: Motion.curve);

  @override
  void dispose() {
    _tabFade.dispose();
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
      // Re-tap on the active tab: back to the tab's root.
      _navigatorKeys[i].currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      _index = i;
      _visited.add(i);
    });
    if (context.reduceMotion) {
      _tabFade.value = 1;
    } else {
      _tabFade.forward(from: 0.35);
    }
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
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _roots.length; i++)
              _visited.contains(i)
                  // Hidden tabs keep their state but their animations
                  // (spinners, transitions) stop ticking: no frames are
                  // computed for what isn't on screen.
                  ? TickerMode(
                      enabled: i == _index,
                      child: FadeTransition(
                        opacity: i == _index ? _tabOpacity : kAlwaysCompleteAnimation,
                        child: Navigator(
                          key: _navigatorKeys[i],
                          onGenerateRoute: (_) => MaterialPageRoute<void>(
                            builder: (_) => _roots[i],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
          ],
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}
