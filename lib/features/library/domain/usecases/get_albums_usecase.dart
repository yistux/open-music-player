import '../entities/album.dart';
import '../repositories/library_repository.dart';

class GetAlbumsUseCase {
  const GetAlbumsUseCase(this._repository);

  final LibraryRepository _repository;

  Future<List<Album>> call() => _repository.getAlbums();
}
