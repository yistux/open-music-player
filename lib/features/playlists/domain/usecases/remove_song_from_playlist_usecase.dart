import '../repositories/playlists_repository.dart';

class RemoveSongFromPlaylistUseCase {
  const RemoveSongFromPlaylistUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call(int playlistId, int songId) =>
      _repository.removeSongFromPlaylist(playlistId, songId);
}
