import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/file_explorer_repository_impl.dart';
import '../../domain/entities/file_explorer_entry.dart';
import '../../domain/repositories/file_explorer_repository.dart';
import '../../domain/usecases/list_directory_usecase.dart';

part 'file_explorer_providers.g.dart';

/// Stateless and cheap — kept alive like `libraryRepositoryProvider`, for
/// the same reason (a single shared instance for the app's lifetime).
@Riverpod(keepAlive: true)
FileExplorerRepository fileExplorerRepository(Ref ref) =>
    const FileExplorerRepositoryImpl();

@riverpod
ListDirectoryUseCase listDirectoryUseCase(Ref ref) =>
    ListDirectoryUseCase(ref.watch(fileExplorerRepositoryProvider));

@riverpod
Future<List<FileExplorerEntry>> directoryEntries(Ref ref, String path) =>
    ref.watch(listDirectoryUseCaseProvider)(path);
