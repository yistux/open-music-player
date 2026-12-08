import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/core/exceptions/app_exception.dart';
import 'package:open_music_player/features/file_explorer/data/repositories/file_explorer_repository_impl.dart';

/// Exercises real `dart:io` listing against a temp directory structure
/// instead of mocking `Directory`/`FileSystemEntity` — more direct and
/// just as deterministic for real I/O, per the plan's test design.
void main() {
  late Directory tempDir;
  const repository = FileExplorerRepositoryImpl();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('file_explorer_test_');
    await Directory('${tempDir.path}/b_folder').create();
    await Directory('${tempDir.path}/a_folder').create();
    await File('${tempDir.path}/song.mp3').create();
    await File('${tempDir.path}/Another.MP3').create();
    await File('${tempDir.path}/notes.txt').create();
    await File('${tempDir.path}/.hidden.mp3').create();
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('rootPath is the standard Android shared-storage root', () {
    expect(repository.rootPath, '/storage/emulated/0');
  });

  test(
    'lists directories first (alphabetical), then audio files '
    '(alphabetical, case-insensitive), excluding hidden and non-audio files',
    () async {
      final entries = await repository.listDirectory(tempDir.path);

      expect(entries.map((e) => e.name).toList(), [
        'a_folder',
        'b_folder',
        'Another.MP3',
        'song.mp3',
      ]);
      expect(entries[0].isDirectory, isTrue);
      expect(entries[1].isDirectory, isTrue);
      expect(entries[2].isDirectory, isFalse);
      expect(entries[3].isDirectory, isFalse);
    },
  );

  test('throws FileSystemAccessException for a non-existent path', () async {
    expect(
      () => repository.listDirectory('${tempDir.path}/does_not_exist'),
      throwsA(isA<FileSystemAccessException>()),
    );
  });
}
