import '../repositories/playlists_repository.dart';

class ToggleFavoriteUseCase {
  const ToggleFavoriteUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call(int songId) => _repository.toggleFavorite(songId);
}
