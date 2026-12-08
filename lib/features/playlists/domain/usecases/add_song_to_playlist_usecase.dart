import '../repositories/playlists_repository.dart';

class AddSongToPlaylistUseCase {
  const AddSongToPlaylistUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call(int playlistId, int songId) =>
      _repository.addSongToPlaylist(playlistId, songId);
}
