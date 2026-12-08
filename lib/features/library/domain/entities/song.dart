/// A single audio track indexed in the device's MediaStore.
///
/// [id] is the stable MediaStore song id — per the `playlists` spec's
/// "Data Isolation from MediaStore" requirement, this is the identifier
/// favorites/playlists/history persist, NOT the file path (which can
/// change on rescan).
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.duration,
    required this.uri,
    required this.filePath,
  });

  final int id;
  final String title;

  /// Never null/empty — missing MediaStore artist tags are normalized to
  /// `'Unknown Artist'` at the datasource mapping boundary (see
  /// `media_store_datasource.dart`), per the `library` spec's "Songs with
  /// missing artist tag" scenario.
  final String artist;

  /// Null when MediaStore has no album tag for this file.
  final String? album;

  /// Null alongside [album] when there is no album tag.
  final int? albumId;

  final Duration duration;

  /// Content URI (`content://...`), used for playback and as a fallback
  /// stable identifier if needed.
  final String uri;

  /// Absolute filesystem path, used only for folder-view grouping.
  final String filePath;
}
