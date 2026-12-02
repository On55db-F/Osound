// =============================================================================
// Coquille de l'app : 3 onglets (Accueil, Recherche, Bibliothèque), chacun
// avec son propre Navigator imbriqué, + mini-lecteur persistant + barre de
// navigation.
//
// Les Navigators imbriqués permettent d'ouvrir une playlist SANS masquer le
// mini-lecteur (comme Spotify). Le lecteur plein écran, lui, s'ouvre sur le
// Navigator racine et recouvre tout.
//
// IndexedStack garde l'état de chaque onglet (position de défilement,
// recherche en cours) ; seuls les onglets déjà visités sont construits.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/player_providers.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../player/diagnostics_sheet.dart';
import '../player/mini_player.dart';
import '../search/search_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  /// Onglets déjà ouverts au moins une fois (construction paresseuse).
  final _visited = <int>{0};

  final _navigatorKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());

  static const _roots = <Widget>[HomeScreen(), SearchScreen(), LibraryScreen()];

  void _select(int i) {
    if (i == _index) {
      // Re-tap sur l'onglet actif : retour à la racine de l'onglet.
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
    // Erreurs de lecture -> SnackBar (listen : aucune reconstruction).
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

    // Le bouton retour Android dépile d'abord le Navigator de l'onglet.
    return NavigatorPopHandler(
      onPopWithResult: (_) => _navigatorKeys[_index].currentState?.maybePop(),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _roots.length; i++)
              _visited.contains(i)
                  ? Navigator(
                      key: _navigatorKeys[i],
                      onGenerateRoute: (_) => MaterialPageRoute<void>(
                        builder: (_) => _roots[i],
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
