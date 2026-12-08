import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../core/exceptions/app_exception.dart';
import '../../domain/entities/file_explorer_entry.dart';
import '../../domain/repositories/file_explorer_repository.dart';

const _audioExtensions = {
  '.mp3',
  '.m4a',
  '.aac',
  '.flac',
  '.wav',
  '.ogg',
  '.opus',
  '.wma',
};

class FileExplorerRepositoryImpl implements FileExplorerRepository {
  const FileExplorerRepositoryImpl();

  /// Standard shared-storage root on Android. If it does not exist on a
  /// given device, [listDirectory] surfaces the normal
  /// `FileSystemAccessException` -> `AppErrorWidget` path — no special
  /// handling here, per the plan's "no crash" decision.
  @override
  String get rootPath => '/storage/emulated/0';

  @override
  Future<List<FileExplorerEntry>> listDirectory(String path) async {
    try {
      final entities = await Directory(path).list().toList();
      final directories = <FileExplorerEntry>[];
      final files = <FileExplorerEntry>[];

      for (final entity in entities) {
        final name = p.basename(entity.path);
        if (name.startsWith('.')) continue;

        if (entity is Directory) {
          directories.add(
            FileExplorerEntry(path: entity.path, name: name, isDirectory: true),
          );
        } else if (entity is File &&
            _audioExtensions.contains(p.extension(name).toLowerCase())) {
          files.add(
            FileExplorerEntry(
              path: entity.path,
              name: name,
              isDirectory: false,
            ),
          );
        }
      }

      int byNameCaseInsensitive(FileExplorerEntry a, FileExplorerEntry b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase());
      directories.sort(byNameCaseInsensitive);
      files.sort(byNameCaseInsensitive);

      return [...directories, ...files];
    } on FileSystemException catch (e) {
      throw FileSystemAccessException(
        'Could not list directory "$path": ${e.message}',
      );
    }
  }
}
