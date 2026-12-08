import '../repositories/player_repository.dart';

class SetShuffleUseCase {
  const SetShuffleUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(bool enabled) => _repository.setShuffleEnabled(enabled);
}
