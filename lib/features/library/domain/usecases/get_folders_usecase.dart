import '../entities/library_folder.dart';
import '../repositories/library_repository.dart';

class GetFoldersUseCase {
  const GetFoldersUseCase(this._repository);

  final LibraryRepository _repository;

  Future<List<LibraryFolder>> call() => _repository.getFolders();
}
