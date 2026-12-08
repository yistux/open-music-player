import '../entities/repeat_mode.dart';
import '../repositories/player_repository.dart';

class SetRepeatModeUseCase {
  const SetRepeatModeUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(RepeatMode mode) => _repository.setRepeatMode(mode);
}
