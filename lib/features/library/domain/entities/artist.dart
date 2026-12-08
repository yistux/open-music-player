/// An artist, derived by grouping [Song]s by display name (see
/// `library_repository_impl.dart`) — not queried directly from MediaStore.
///
/// Grouped by name rather than a MediaStore `artist_id` so that songs with
/// a missing/null artist tag deterministically fall into one
/// `'Unknown Artist'` bucket, per the `library` spec.
class Artist {
  const Artist({
    required this.name,
    required this.trackCount,
    required this.albumCount,
  });

  final String name;
  final int trackCount;
  final int albumCount;
}
