import '../entities/playlist.dart';

/// User-owned persistence: favorites, custom playlists, recently-played
/// history — stored locally via drift, per the `playlists` spec.
///
/// Song references are the stable MediaStore song id (matching
/// `Song.id`), per the spec's "Data Isolation from MediaStore"
/// requirement — re-scanning the library must not lose/duplicate this
/// data. Whether a referenced id still exists in the current library
/// listing is a presentation-layer concern (cross-referencing against
/// `LibraryRepository`), not this repository's.
abstract interface class PlaylistsRepository {
  Stream<Set<int>> watchFavoriteSongIds();

  /// Idempotent per the spec's "Duplicate favorite action" scenario:
  /// toggles (inserts if absent, deletes if present) — never creates a
  /// duplicate record for the same song.
  Future<void> toggleFavorite(int songId);

  Stream<List<Playlist>> watchPlaylists();

  /// Returns the new playlist's id.
  Future<int> createPlaylist(String name);

  /// Per the spec's "Delete a playlist currently playing" scenario: only
  /// removes persisted data — does not touch any in-memory playback
  /// queue (which is a snapshot, not a live reference).
  Future<void> deletePlaylist(int playlistId);

  /// Appends to the end of the ordered list, per the spec's "Add song to
  /// playlist preserves order" scenario.
  Future<void> addSongToPlaylist(int playlistId, int songId);

  Future<void> removeSongFromPlaylist(int playlistId, int songId);

  /// Moves [songId] to [newPosition] (0-based) within [playlistId],
  /// shifting the rest of the list deterministically.
  Future<void> reorderPlaylistSong(int playlistId, int songId, int newPosition);

  /// Ordered by playlist position.
  Stream<List<int>> watchPlaylistSongIds(int playlistId);

  /// Records a history entry ONLY if [played] clears the qualifying
  /// threshold — `min(50% of songDuration, 30s)` — per the spec's
  /// "Skip before threshold" scenario. No-ops otherwise.
  Future<void> recordPlayback({
    required int songId,
    required Duration played,
    required Duration songDuration,
  });

  /// Most-recently-played first. Bounded to the spec's confirmed cap of
  /// 500 entries (oldest evicted on insert past the cap) — enforced at
  /// write time, not read time.
  Stream<List<int>> watchHistorySongIds();
}
