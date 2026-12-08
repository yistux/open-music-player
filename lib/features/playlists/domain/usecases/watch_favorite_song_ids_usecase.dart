import '../repositories/playlists_repository.dart';

class WatchFavoriteSongIdsUseCase {
  const WatchFavoriteSongIdsUseCase(this._repository);

  final PlaylistsRepository _repository;

  Stream<Set<int>> call() => _repository.watchFavoriteSongIds();
}
