import '../entities/song.dart';
import '../repositories/library_repository.dart';

class GetSongsUseCase {
  const GetSongsUseCase(this._repository);

  final LibraryRepository _repository;

  Future<List<Song>> call() => _repository.getSongs();
}
