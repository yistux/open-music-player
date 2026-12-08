import '../repositories/playlists_repository.dart';

class WatchHistorySongIdsUseCase {
  const WatchHistorySongIdsUseCase(this._repository);

  final PlaylistsRepository _repository;

  Stream<List<int>> call() => _repository.watchHistorySongIds();
}
