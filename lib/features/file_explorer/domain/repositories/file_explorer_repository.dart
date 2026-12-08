import '../entities/file_explorer_entry.dart';

/// Gateway to the real filesystem — the `file_explorer` fallback feature's
/// deliberate alternative to the MediaStore-backed `LibraryRepository`,
/// used when scanning fails to find songs/folders.
abstract interface class FileExplorerRepository {
  /// Standard shared-storage root on Android (`/storage/emulated/0`) —
  /// the starting point when no explicit path is given.
  String get rootPath;

  /// Lists [path], directories first then audio files, both
  /// alphabetical (case-insensitive) within their group. Hidden entries
  /// (dotfiles) and non-audio files are excluded.
  ///
  /// Throws `FileSystemAccessException` (see `core/exceptions`) if the
  /// path cannot be listed — permission denied, path no longer exists,
  /// etc.
  Future<List<FileExplorerEntry>> listDirectory(String path);
}
