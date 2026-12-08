/// A user-created playlist container. Song membership/order lives
/// separately (see [PlaylistsRepository.watchPlaylistSongIds]) — not
/// embedded here, so listing playlists never requires loading every
/// member song.
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  final int id;
  final String name;
  final DateTime createdAt;
}
