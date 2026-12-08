import '../repositories/player_repository.dart';

class SeekUseCase {
  const SeekUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(Duration position) => _repository.seek(position);
}
