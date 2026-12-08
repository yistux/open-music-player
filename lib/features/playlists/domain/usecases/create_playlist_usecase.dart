import '../repositories/playlists_repository.dart';

class CreatePlaylistUseCase {
  const CreatePlaylistUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<int> call(String name) => _repository.createPlaylist(name);
}
