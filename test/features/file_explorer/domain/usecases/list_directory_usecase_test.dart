import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_music_player/features/file_explorer/domain/entities/file_explorer_entry.dart';
import 'package:open_music_player/features/file_explorer/domain/repositories/file_explorer_repository.dart';
import 'package:open_music_player/features/file_explorer/domain/usecases/list_directory_usecase.dart';

class MockFileExplorerRepository extends Mock
    implements FileExplorerRepository {}

void main() {
  test('delegates to the repository with the given path', () async {
    final repository = MockFileExplorerRepository();
    const entries = [
      FileExplorerEntry(path: '/a', name: 'a', isDirectory: true),
    ];
    when(
      () => repository.listDirectory('/some/path'),
    ).thenAnswer((_) async => entries);

    final useCase = ListDirectoryUseCase(repository);
    final result = await useCase('/some/path');

    expect(result, entries);
    verify(() => repository.listDirectory('/some/path')).called(1);
  });
}
