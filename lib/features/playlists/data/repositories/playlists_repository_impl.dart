import '../../domain/entities/playlist.dart';
import '../../domain/repositories/playlists_repository.dart';
import '../datasources/playlists_datasource.dart';

class PlaylistsRepositoryImpl implements PlaylistsRepository {
  PlaylistsRepositoryImpl(this._dataSource);

  final PlaylistsDataSource _dataSource;

  @override
  Stream<Set<int>> watchFavoriteSongIds() => _dataSource.watchFavoriteSongIds();

  @override
  Future<void> toggleFavorite(int songId) => _dataSource.toggleFavorite(songId);

  @override
  Stream<List<Playlist>> watchPlaylists() => _dataSource.watchPlaylists();

  @override
  Future<int> createPlaylist(String name) => _dataSource.createPlaylist(name);

  @override
  Future<void> deletePlaylist(int playlistId) =>
      _dataSource.deletePlaylist(playlistId);

  @override
  Future<void> addSongToPlaylist(int playlistId, int songId) =>
      _dataSource.addSongToPlaylist(playlistId, songId);

  @override
  Future<void> removeSongFromPlaylist(int playlistId, int songId) =>
      _dataSource.removeSongFromPlaylist(playlistId, songId);

  @override
  Future<void> reorderPlaylistSong(
    int playlistId,
    int songId,
    int newPosition,
  ) => _dataSource.reorderPlaylistSong(playlistId, songId, newPosition);

  @override
  Stream<List<int>> watchPlaylistSongIds(int playlistId) =>
      _dataSource.watchPlaylistSongIds(playlistId);

  @override
  Future<void> recordPlayback({
    required int songId,
    required Duration played,
    required Duration songDuration,
  }) {
    // `min(50% duration, 30s)` — confirmed default per the `playlists`
    // spec's "Recently-Played History" requirement. Computed here (pure
    // math, engine-agnostic); the datasource always records
    // unconditionally once called, per its own contract.
    final halfDuration = Duration(
      microseconds: songDuration.inMicroseconds ~/ 2,
    );
    final threshold = halfDuration < const Duration(seconds: 30)
        ? halfDuration
        : const Duration(seconds: 30);

    if (played < threshold) {
      // Per the "Skip before threshold" scenario: no entry recorded.
      return Future.value();
    }

    return _dataSource.recordHistoryEntry(songId);
  }

  @override
  Stream<List<int>> watchHistorySongIds() => _dataSource.watchHistorySongIds();
}
