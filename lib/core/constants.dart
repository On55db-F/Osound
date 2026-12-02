// =============================================================================
// Global constants and feature switches.
// =============================================================================

/// Display name of the app.
const kAppName = 'Osound';

/// On-disk track cache, built into the chunked download
/// (lib/audio/chunked_audio_source.dart): a track played to the end is
/// replayed from disk, with no network.
const kEnableDiskCache = true;

/// Download the first chunk of the next track ahead of time (once the
/// current one is fully downloaded), so it starts instantly.
const kPrefetchNextHead = true;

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
