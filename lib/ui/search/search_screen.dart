// =============================================================================
// Recherche avec "debounce" : la requête réseau ne part qu'après une courte
// pause de frappe (kSearchDebounce). Les résultats sont gardés 2 min en
// mémoire (voir searchResultsProvider) pour un retour arrière instantané.
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/track_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  void _submit(String text) {
    _debounce?.cancel();
    setState(() => _query = text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              onSubmitted: _submit,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Titres, artistes…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (_, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            _submit('');
                          },
                        ),
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const Center(
                    child: Text('Cherche un titre ou un artiste',
                        style: TextStyle(color: Colors.white60)),
                  )
                : _SearchResults(query: _query),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(query));
    return AsyncView(
      value: results,
      onRetry: () => ref.invalidate(searchResultsProvider(query)),
      data: (tracks) {
        if (tracks.isEmpty) {
          return const Center(child: Text('Aucun résultat'));
        }
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: tracks.length,
          itemBuilder: (context, i) => TrackTile(
            track: tracks[i],
            // Lancer un résultat : on joue ce titre puis la suite des
            // résultats (comportement "radio de recherche").
            onTap: () => ref
                .read(playerControllerProvider)
                .playTracks(tracks, startIndex: i),
          ),
        );
      },
    );
  }
}
