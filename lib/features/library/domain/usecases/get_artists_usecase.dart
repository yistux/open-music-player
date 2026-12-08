import '../entities/artist.dart';
import '../repositories/library_repository.dart';

class GetArtistsUseCase {
  const GetArtistsUseCase(this._repository);

  final LibraryRepository _repository;

  Future<List<Artist>> call() => _repository.getArtists();
}
