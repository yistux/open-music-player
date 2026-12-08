/// A single entry (file or directory) found while browsing the real
/// filesystem, as opposed to a MediaStore-indexed `Song` — this is the
/// `file_explorer` fallback feature's own, deliberately minimal entity.
class FileExplorerEntry {
  const FileExplorerEntry({
    required this.path,
    required this.name,
    required this.isDirectory,
  });

  final String path;
  final String name;
  final bool isDirectory;
}
