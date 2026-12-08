import '../repositories/player_repository.dart';

class PlayUseCase {
  const PlayUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call() => _repository.play();
}
