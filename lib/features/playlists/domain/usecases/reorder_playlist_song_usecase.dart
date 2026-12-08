import '../repositories/playlists_repository.dart';

class ReorderPlaylistSongUseCase {
  const ReorderPlaylistSongUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call(int playlistId, int songId, int newPosition) =>
      _repository.reorderPlaylistSong(playlistId, songId, newPosition);
}
