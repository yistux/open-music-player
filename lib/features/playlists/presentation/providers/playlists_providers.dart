import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/providers/library_providers.dart';
// drift generates a row data class named `Playlist` for the `Playlists`
// table (singularized table name) — collides by name with the domain
// entity of the same name. Hidden here since providers only need
// `AppDatabase` itself from this import; same collision category as
// `just_audio`'s `PlayerState` vs the domain `PlayerState`.
import '../../data/datasources/app_database.dart' hide Playlist;
import '../../data/datasources/drift_datasource.dart';
import '../../data/repositories/playlists_repository_impl.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/repositories/playlists_repository.dart';
import '../../domain/usecases/add_song_to_playlist_usecase.dart';
import '../../domain/usecases/create_playlist_usecase.dart';
import '../../domain/usecases/delete_playlist_usecase.dart';
import '../../domain/usecases/record_playback_usecase.dart';
import '../../domain/usecases/remove_song_from_playlist_usecase.dart';
import '../../domain/usecases/reorder_playlist_song_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/watch_favorite_song_ids_usecase.dart';
import '../../domain/usecases/watch_history_song_ids_usecase.dart';
import '../../domain/usecases/watch_playlist_song_ids_usecase.dart';
import '../../domain/usecases/watch_playlists_usecase.dart';

part 'playlists_providers.g.dart';

/// Kept alive: a single `drift` connection for the app's lifetime, per
/// `AppDatabase`'s own `LazyDatabase`-backed design (opens once, lazily,
/// on first query).
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
PlaylistsRepository playlistsRepository(Ref ref) =>
    PlaylistsRepositoryImpl(DriftDataSource(ref.watch(appDatabaseProvider)));

@riverpod
ToggleFavoriteUseCase toggleFavoriteUseCase(Ref ref) =>
    ToggleFavoriteUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
CreatePlaylistUseCase createPlaylistUseCase(Ref ref) =>
    CreatePlaylistUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
DeletePlaylistUseCase deletePlaylistUseCase(Ref ref) =>
    DeletePlaylistUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
AddSongToPlaylistUseCase addSongToPlaylistUseCase(Ref ref) =>
    AddSongToPlaylistUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
RemoveSongFromPlaylistUseCase removeSongFromPlaylistUseCase(Ref ref) =>
    RemoveSongFromPlaylistUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
ReorderPlaylistSongUseCase reorderPlaylistSongUseCase(Ref ref) =>
    ReorderPlaylistSongUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
RecordPlaybackUseCase recordPlaybackUseCase(Ref ref) =>
    RecordPlaybackUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
WatchFavoriteSongIdsUseCase watchFavoriteSongIdsUseCase(Ref ref) =>
    WatchFavoriteSongIdsUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
WatchPlaylistsUseCase watchPlaylistsUseCase(Ref ref) =>
    WatchPlaylistsUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
WatchPlaylistSongIdsUseCase watchPlaylistSongIdsUseCase(Ref ref) =>
    WatchPlaylistSongIdsUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
WatchHistorySongIdsUseCase watchHistorySongIdsUseCase(Ref ref) =>
    WatchHistorySongIdsUseCase(ref.watch(playlistsRepositoryProvider));

@riverpod
Stream<Set<int>> favorites(Ref ref) =>
    ref.watch(watchFavoriteSongIdsUseCaseProvider)();

/// Kept alive (unlike most `@riverpod` streams here): `SongListView`'s
/// "Add to playlist" dialog reads this via a bare `ref.read(...future)`
/// from a tap handler, with nothing else watching it at that moment.
/// Found empirically on a real API 36 emulator: with plain `autoDispose`,
/// `NativeDatabase.createInBackground`'s background-isolate round trip for
/// the underlying drift `.watch()` query's first emission is slow enough
/// that the autoDispose GC fires and tears the provider down mid-flight,
/// throwing "provider was disposed during loading state, yet no value
/// could be emitted" — silently swallowed by that dialog's `catchError`
/// into a false "no playlists yet", even with playlists genuinely present
/// in the database. Same fix category as [appDatabaseProvider]/
/// [playlistsRepositoryProvider] above.
@Riverpod(keepAlive: true)
Stream<List<Playlist>> playlists(Ref ref) =>
    ref.watch(watchPlaylistsUseCaseProvider)();

/// `riverpod_generator` turns the extra [playlistId] parameter into a
/// family provider automatically (`watchPlaylistSongIdsProvider(id)`).
@riverpod
Stream<List<int>> watchPlaylistSongIds(Ref ref, int playlistId) =>
    ref.watch(watchPlaylistSongIdsUseCaseProvider)(playlistId);

@riverpod
Stream<List<int>> history(Ref ref) =>
    ref.watch(watchHistorySongIdsUseCaseProvider)();

/// Joins favorite song ids with the full library listing so the UI can
/// show titles/artists, not bare ids. Deliberately `ref.watch` (not
/// `ref.watch(...future)`) on [favoritesProvider] — watching `.future` on
/// a `StreamProvider` only resolves its FIRST emission and does NOT
/// re-trigger on later ones, a known Riverpod gotcha; watching the
/// `AsyncValue` directly re-runs this provider on every favorites change.
///
/// Per the `playlists` spec's "Favorited song deleted from device"
/// scenario: a favorite id with no matching song is simply absent from
/// the intersection below (the "omit it" implementation choice).
@riverpod
Future<List<Song>> favoriteSongs(Ref ref) async {
  final favoriteIds = ref.watch(favoritesProvider).value ?? const <int>{};
  final allSongs = await ref.watch(songsProvider.future);
  return allSongs.where((song) => favoriteIds.contains(song.id)).toList();
}

/// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
/// joins a playlist's ordered song ids with the full library listing, so
/// `PlaylistDetailPage` can render titles/artists in position order
/// without re-querying MediaStore itself. Same join pattern/gotcha as
/// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
/// re-runs on every reorder/add/remove, not just the first emission.
@riverpod
Future<List<Song>> playlistSongs(Ref ref, int playlistId) async {
  final orderedIds =
      ref.watch(watchPlaylistSongIdsProvider(playlistId)).value ??
      const <int>[];
  final allSongs = await ref.watch(songsProvider.future);
  final byId = {for (final song in allSongs) song.id: song};
  // Preserves `orderedIds`' order (position-ordered, per
  // `watchPlaylistSongIds`'s contract) — a `.where()` on `allSongs` would
  // silently re-sort by library order instead. Per the `playlists` spec's
  // "Favorited song deleted from device" scenario (same rule applied to
  // playlist membership): an id with no matching song is simply omitted.
  return orderedIds
      .map((id) => byId[id])
      .whereType<Song>()
      .toList(growable: false);
}
