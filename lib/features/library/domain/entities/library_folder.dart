import 'song.dart';

/// A folder-based grouping of songs by parent directory, derived from each
/// [Song.filePath] (see `library_repository_impl.dart`) — MediaStore/
/// `on_audio_query` has no native folder-query API.
class LibraryFolder {
  const LibraryFolder({
    required this.path,
    required this.name,
    required this.songs,
  });

  /// Absolute parent-directory path — the grouping key.
  final String path;

  /// Basename of [path], for display.
  final String name;

  final List<Song> songs;
}
