/// An album, derived by grouping [Song]s by `albumId` (see
/// `library_repository_impl.dart`) — not queried directly from MediaStore.
class Album {
  const Album({
    required this.id,
    required this.name,
    required this.artist,
    required this.trackCount,
    required this.artworkUri,
  });

  /// MediaStore `album_id`, or `-1` for the defensive "no album tag"
  /// bucket (not spec-mandated, kept for robustness symmetry with the
  /// artist "Unknown Artist" bucket).
  final int id;
  final String name;
  final String artist;
  final int trackCount;

  /// Conventional Android MediaStore album-art content URI
  /// (`content://media/external/audio/albumart/<id>`). Not guaranteed to
  /// resolve on every OEM/API level — this is a reference, not a
  /// guarantee of loadable artwork bytes.
  final String artworkUri;
}
