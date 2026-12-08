import '../repositories/player_repository.dart';

class PreviousUseCase {
  const PreviousUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call() => _repository.previous();
}
