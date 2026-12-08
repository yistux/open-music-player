import '../entities/file_explorer_entry.dart';
import '../repositories/file_explorer_repository.dart';

class ListDirectoryUseCase {
  const ListDirectoryUseCase(this._repository);

  final FileExplorerRepository _repository;

  Future<List<FileExplorerEntry>> call(String path) =>
      _repository.listDirectory(path);
}
