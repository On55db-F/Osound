// =============================================================================
// Search with "debounce": the network request only goes out after a short
// typing pause (kSearchDebounce). Results are kept in memory for 2 min
// (see searchResultsProvider) for an instant back navigation.
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../shell/tab_scroll.dart';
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
                hintText: context.l10n.searchHint,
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
                ? Center(
                    child: Text(context.l10n.searchPrompt,
                        style: TextStyle(color: context.muted(0.60))),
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
          return Center(child: Text(context.l10n.noResults));
        }
        return ListView.builder(
          controller: TabScroll.maybeOf(context),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: tracks.length,
          itemBuilder: (context, i) => TrackTile(
            track: tracks[i],
            // Starting a result: play this track then the rest of the
            // results ("search radio" behavior).
            onTap: () => ref
                .read(playerControllerProvider)
                .playTracks(tracks, startIndex: i),
          ),
        );
      },
    );
  }
}
