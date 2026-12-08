import 'package:path/path.dart' as p;

import '../../../../core/exceptions/app_exception.dart';
import '../../../../core/permissions/domain/entities/app_permission_status.dart';
import '../../../../core/permissions/domain/repositories/permission_gateway.dart';
import '../../domain/entities/album.dart';
import '../../domain/entities/artist.dart';
import '../../domain/entities/library_folder.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/media_store_datasource.dart';

/// Permission-gated implementation of [LibraryRepository].
///
/// [Album]/[Artist]/[LibraryFolder] are all derived in pure Dart from
/// [getSongs]'s result rather than queried separately from MediaStore —
/// per the `library` spec, these are explicitly "derived" groupings, and
/// centralizing the single MediaStore round-trip here keeps the
/// permission gate and the empty-library/revoked-mid-session handling in
/// one place.
class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl(this._dataSource, this._permissionGateway);

  final MediaStoreDataSource _dataSource;
  final PermissionGateway _permissionGateway;

  @override
  Future<List<Song>> getSongs() async {
    // Re-checked on EVERY call (not cached/short-circuited after the first
    // success) — per the `library` spec's "Permission revoked mid-session"
    // scenario, which requires detecting revocation on each scan, not just
    // before the first one.
    final status = await _permissionGateway.checkAudioPermissionStatus();
    if (status != AppPermissionStatus.granted) {
      throw const PermissionRequiredException(
        'Audio library permission is not granted.',
      );
    }

    // A genuinely empty library returns an empty list from the
    // datasource already — nothing extra required here to satisfy the
    // "empty library -> empty list, not error" scenario.
    return _dataSource.getSongs();
  }

  @override
  Future<List<Album>> getAlbums() async {
    final songs = await getSongs();
    final byAlbum = <Object, List<Song>>{};
    for (final song in songs) {
      final key = song.albumId ?? '${song.album}|${song.artist}';
      byAlbum.putIfAbsent(key, () => []).add(song);
    }

    return byAlbum.values.map((songsInAlbum) {
      final first = songsInAlbum.first;
      return Album(
        // -1 sentinel for the defensive "no album tag" bucket, per
        // Album.id's doc — mirrors the Artist "Unknown Artist" bucket.
        id: first.albumId ?? -1,
        name: first.album ?? 'Unknown Album',
        artist: first.artist,
        trackCount: songsInAlbum.length,
        artworkUri: first.albumId != null
            ? 'content://media/external/audio/albumart/${first.albumId}'
            : '',
      );
    }).toList();
  }

  @override
  Future<List<Artist>> getArtists() async {
    final songs = await getSongs();
    final byArtist = <String, List<Song>>{};
    for (final song in songs) {
      byArtist.putIfAbsent(song.artist, () => []).add(song);
    }

    return byArtist.entries.map((entry) {
      final albumIds = entry.value.map((song) => song.albumId).toSet();
      return Artist(
        name: entry.key,
        trackCount: entry.value.length,
        albumCount: albumIds.length,
      );
    }).toList();
  }

  @override
  Future<List<LibraryFolder>> getFolders() async {
    final songs = await getSongs();
    final byFolder = <String, List<Song>>{};
    for (final song in songs) {
      final folderPath = p.dirname(song.filePath);
      byFolder.putIfAbsent(folderPath, () => []).add(song);
    }

    return byFolder.entries.map((entry) {
      return LibraryFolder(
        path: entry.key,
        name: p.basename(entry.key),
        songs: entry.value,
      );
    }).toList();
  }
}
