// =============================================================================
// Global constants and feature switches.
// =============================================================================

/// Display name of the app.
const kAppName = 'Osound';

// On-disk track cache: removed for now (it relied on
// LockCachingAudioSource, which downloads the whole file at once and was
// blocked by YouTube). Tracks already in the cache are still played. To be
// rebuilt on top of ChunkedAudioSource (lib/audio/chunked_audio_source.dart).

/// Audio decoding offloaded to the DSP (Android). Big battery win with the
/// screen off, but some devices wrongly claim to support it (dropouts, frozen
/// position, player that never starts).
/// DISABLED until playback is validated on a device: this rules out one
/// possible cause of the endless loading. Re-enable afterwards.
const kEnableAndroidAudioOffload = false;

/// Search debounce delay: the network is only queried once the user has
/// stopped typing (fewer requests = less radio usage).
const kSearchDebounce = Duration(milliseconds: 450);

/// Fallback query for the "Recommendations" section when history is empty
/// (ASSUMPTION: editorial choice, adjust as needed).
const kDefaultDiscoveryQuery = 'top hits';
