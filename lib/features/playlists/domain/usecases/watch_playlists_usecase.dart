import '../entities/playlist.dart';
import '../repositories/playlists_repository.dart';

class WatchPlaylistsUseCase {
  const WatchPlaylistsUseCase(this._repository);

  final PlaylistsRepository _repository;

  Stream<List<Playlist>> call() => _repository.watchPlaylists();
}
