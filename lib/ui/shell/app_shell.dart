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
// only tabs already visited are built.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  /// Tabs opened at least once (lazy building).
  final _visited = <int>{0};

  final _navigatorKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());

  static const _roots = <Widget>[HomeScreen(), SearchScreen(), LibraryScreen()];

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
        SnackBar(content: Text('Osound a été mis à jour en version $updatedTo')),
      );
    }
    // Let the app settle first: startup stays as fast as before.
    await Future<void>.delayed(const Duration(seconds: 3));
    final release = await updater.checkAtStartup();
    if (release != null && mounted) {
      await showUpdateDialog(context, release, fromStartup: true);
    }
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
            label: 'Détails',
            onPressed: () => showDiagnosticsSheet(context),
          ),
        ));
    });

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
                      child: Navigator(
                        key: _navigatorKeys[i],
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          builder: (_) => _roots[i],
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
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Accueil',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  label: 'Rechercher',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music_rounded),
                  label: 'Bibliothèque',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
