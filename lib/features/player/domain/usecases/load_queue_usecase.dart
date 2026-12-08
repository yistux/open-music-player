import '../../../library/domain/entities/song.dart';
import '../repositories/player_repository.dart';

class LoadQueueUseCase {
  const LoadQueueUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(List<Song> queue, {int initialIndex = 0}) =>
      _repository.loadQueue(queue, initialIndex: initialIndex);
}
