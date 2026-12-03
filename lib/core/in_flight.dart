// =============================================================================
// InFlight: shares one running request between callers asking for the same
// key at the same time (e.g. the UI and the prefetch resolving the same
// track), and forgets it once done.
// =============================================================================

class InFlight<K, V> {
  final _running = <K, Future<V>>{};

  /// Number of requests currently running (for tests).
  int get length => _running.length;

  /// The request running for [key], if any.
  Future<V>? current(K key) => _running[key];

  /// Returns the running request for [key], or starts [task].
  Future<V> run(K key, Future<V> Function() task) {
    final existing = _running[key];
    if (existing != null) return existing;
    late final Future<V> future;
    // Block body on purpose: `() => _running.remove(key)` would return the
    // removed Future, i.e. this very future, and whenComplete would wait on
    // itself forever (the v0.1.1 "stuck after the stream was found" bug).
    future = task().whenComplete(() {
      _running.remove(key);
    });
    _running[key] = future;
    return future;
  }
}
