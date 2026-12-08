import '../repositories/playlists_repository.dart';

class RecordPlaybackUseCase {
  const RecordPlaybackUseCase(this._repository);

  final PlaylistsRepository _repository;

  Future<void> call({
    required int songId,
    required Duration played,
    required Duration songDuration,
  }) => _repository.recordPlayback(
    songId: songId,
    played: played,
    songDuration: songDuration,
  );
}
