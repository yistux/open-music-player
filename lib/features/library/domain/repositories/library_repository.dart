import '../entities/album.dart';
import '../entities/artist.dart';
import '../entities/library_folder.dart';
import '../entities/song.dart';

/// Gateway to the device's local audio library.
///
/// Every method is permission-gated: per the `library` spec's
/// "Permission-Gated Scanning" requirement, implementations MUST check
/// current audio-permission status before touching MediaStore and MUST
/// throw `PermissionRequiredException` (see `core/exceptions`) instead of
/// returning an empty list or invoking the datasource — including on
/// every call, to detect permission revoked mid-session.
abstract interface class LibraryRepository {
  /// Throws `PermissionRequiredException` if audio permission is not
  /// granted; throws `MediaStoreException` if the underlying MediaStore
  /// query fails. Returns an empty list (not an error) for a genuinely
  /// empty library.
  Future<List<Song>> getSongs();

  /// Derived from [getSongs] by grouping on album identity — see
  /// `library_repository_impl.dart`. Same exception contract as
  /// [getSongs].
  Future<List<Album>> getAlbums();

  /// Derived from [getSongs] by grouping on artist display name, with a
  /// deterministic `'Unknown Artist'` bucket for missing tags. Same
  /// exception contract as [getSongs].
  Future<List<Artist>> getArtists();

  /// Derived from [getSongs] by grouping on parent directory. Same
  /// exception contract as [getSongs].
  Future<List<LibraryFolder>> getFolders();
}
