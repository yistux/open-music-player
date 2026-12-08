import '../repositories/player_repository.dart';

class NextUseCase {
  const NextUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call() => _repository.next();
}
