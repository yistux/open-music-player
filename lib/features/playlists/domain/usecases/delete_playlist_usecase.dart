import '../repositories/playlists_repository.dart';

class DeletePlaylistUseCase {
  const DeletePlaylistUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call(int playlistId) => _repository.deletePlaylist(playlistId);
}
