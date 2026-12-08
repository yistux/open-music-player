import 'package:drift/drift.dart';

import '../../domain/entities/playlist.dart' as entities;
import 'app_database.dart';
import 'playlists_datasource.dart';

/// `Playlist` (drift's generated DataClass for the `playlists` table, from
/// `app_database.g.dart`) collides by name with the domain entity —
/// imported here as `entities.Playlist` to disambiguate; the bare
/// `Playlist` name in this file always refers to drift's generated class.
class DriftDataSource implements PlaylistsDataSource {
  DriftDataSource(this._db);

  final AppDatabase _db;

  /// Confirmed default per the `playlists` spec's assumptions — oldest
  /// entries evicted on insert once exceeded.
  static const _historyCap = 500;

  @override
  Stream<Set<int>> watchFavoriteSongIds() {
    return _db
        .select(_db.favorites)
        .watch()
        .map((rows) => rows.map((row) => int.parse(row.songId)).toSet());
  }

  @override
  Future<void> toggleFavorite(int songId) async {
    final id = songId.toString();
    final existing = await (_db.select(
      _db.favorites,
    )..where((tbl) => tbl.songId.equals(id))).getSingleOrNull();

    if (existing != null) {
      await (_db.delete(
        _db.favorites,
      )..where((tbl) => tbl.songId.equals(id))).go();
    } else {
      await _db
          .into(_db.favorites)
          .insert(FavoritesCompanion.insert(songId: id));
    }
  }

  @override
  Stream<List<entities.Playlist>> watchPlaylists() {
    return _db
        .select(_db.playlists)
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => entities.Playlist(
                  id: row.id,
                  name: row.name,
                  createdAt: row.createdAt,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<int> createPlaylist(String name) {
    return _db
        .into(_db.playlists)
        .insert(PlaylistsCompanion.insert(name: name));
  }

  @override
  Future<void> deletePlaylist(int playlistId) async {
    // `PlaylistSongs.playlistId` has `onDelete: KeyAction.cascade` (see
    // app_database.dart), so member rows are removed automatically.
    await (_db.delete(
      _db.playlists,
    )..where((tbl) => tbl.id.equals(playlistId))).go();
  }

  @override
  Future<void> addSongToPlaylist(int playlistId, int songId) async {
    final existingRows = await (_db.select(
      _db.playlistSongs,
    )..where((tbl) => tbl.playlistId.equals(playlistId))).get();

    // Appends to the end, per the spec's "Add song to playlist preserves
    // order" scenario.
    final nextPosition = existingRows.isEmpty
        ? 0
        : existingRows
                  .map((row) => row.position)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    await _db
        .into(_db.playlistSongs)
        .insert(
          PlaylistSongsCompanion.insert(
            playlistId: playlistId,
            songId: songId.toString(),
            position: nextPosition,
          ),
        );
  }

  @override
  Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
    await (_db.delete(_db.playlistSongs)..where(
          (tbl) =>
              tbl.playlistId.equals(playlistId) &
              tbl.songId.equals(songId.toString()),
        ))
        .go();
  }

  @override
  Future<void> reorderPlaylistSong(
    int playlistId,
    int songId,
    int newPosition,
  ) async {
    await _db.transaction(() async {
      final rows =
          await (_db.select(_db.playlistSongs)
                ..where((tbl) => tbl.playlistId.equals(playlistId))
                ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
              .get();

      final orderedIds = rows.map((row) => row.songId).toList();
      final targetId = songId.toString();
      orderedIds.remove(targetId);
      final clampedPosition = newPosition.clamp(0, orderedIds.length);
      orderedIds.insert(clampedPosition, targetId);

      for (var i = 0; i < orderedIds.length; i++) {
        await (_db.update(_db.playlistSongs)..where(
              (tbl) =>
                  tbl.playlistId.equals(playlistId) &
                  tbl.songId.equals(orderedIds[i]),
            ))
            .write(PlaylistSongsCompanion(position: Value(i)));
      }
    });
  }

  @override
  Stream<List<int>> watchPlaylistSongIds(int playlistId) {
    return (_db.select(_db.playlistSongs)
          ..where((tbl) => tbl.playlistId.equals(playlistId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
        .watch()
        .map((rows) => rows.map((row) => int.parse(row.songId)).toList());
  }

  @override
  Future<void> recordHistoryEntry(int songId) async {
    await _db.transaction(() async {
      await _db
          .into(_db.history)
          .insert(HistoryCompanion.insert(songId: songId.toString()));

      final rows = await (_db.select(
        _db.history,
      )..orderBy([(tbl) => OrderingTerm.asc(tbl.playedAt)])).get();

      if (rows.length > _historyCap) {
        final idsToEvict = rows
            .take(rows.length - _historyCap)
            .map((row) => row.id)
            .toList();
        await (_db.delete(
          _db.history,
        )..where((tbl) => tbl.id.isIn(idsToEvict))).go();
      }
    });
  }

  @override
  Stream<List<int>> watchHistorySongIds() {
    return (_db.select(_db.history)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.playedAt)]))
        .watch()
        .map((rows) => rows.map((row) => int.parse(row.songId)).toList());
  }
}
