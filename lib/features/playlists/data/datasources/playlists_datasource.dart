import '../../domain/entities/playlist.dart';

/// Isolates drift's generated types to this file and
/// `drift_datasource.dart` — song references cross this boundary as
/// `int` (matching `Song.id`); the `String` column type in `app_database`
/// is a storage detail converted here, not leaked to the domain.
///
/// Returns domain [Playlist] entities directly (no intermediate model),
/// per the same rationale as `library`'s datasource.
abstract interface class PlaylistsDataSource {
  Stream<Set<int>> watchFavoriteSongIds();
  Future<void> toggleFavorite(int songId);

  Stream<List<Playlist>> watchPlaylists();
  Future<int> createPlaylist(String name);
  Future<void> deletePlaylist(int playlistId);
  Future<void> addSongToPlaylist(int playlistId, int songId);
  Future<void> removeSongFromPlaylist(int playlistId, int songId);
  Future<void> reorderPlaylistSong(int playlistId, int songId, int newPosition);
  Stream<List<int>> watchPlaylistSongIds(int playlistId);

  /// Inserts the entry and evicts the oldest row(s) if the 500-entry cap
  /// is exceeded. Threshold checking (whether this play even qualifies)
  /// happens in `PlaylistsRepositoryImpl`, not here — this method always
  /// records unconditionally once called.
  Future<void> recordHistoryEntry(int songId);

  /// Most-recently-played first.
  Stream<List<int>> watchHistorySongIds();
}
