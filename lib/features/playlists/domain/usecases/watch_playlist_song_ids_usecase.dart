import '../repositories/playlists_repository.dart';

class WatchPlaylistSongIdsUseCase {
  const WatchPlaylistSongIdsUseCase(this._repository);

  final PlaylistsRepository _repository;

  Stream<List<int>> call(int playlistId) =>
      _repository.watchPlaylistSongIds(playlistId);
}
