import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/permissions/presentation/providers/permission_providers.dart';
import '../../data/datasources/media_store_datasource.dart';
import '../../data/repositories/library_repository_impl.dart';
import '../../domain/entities/album.dart';
import '../../domain/entities/artist.dart';
import '../../domain/entities/library_folder.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/library_repository.dart';
import '../../domain/usecases/get_albums_usecase.dart';
import '../../domain/usecases/get_artists_usecase.dart';
import '../../domain/usecases/get_folders_usecase.dart';
import '../../domain/usecases/get_songs_usecase.dart';

part 'library_providers.g.dart';

/// `OnAudioQueryDataSource.live()` constructs its own `on_audio_query`
/// client internally (see that constructor's doc) — this provider never
/// imports `on_audio_query` itself, per ADR-001's single-file isolation.
@Riverpod(keepAlive: true)
MediaStoreDataSource mediaStoreDataSource(Ref ref) =>
    OnAudioQueryDataSource.live();

@Riverpod(keepAlive: true)
LibraryRepository libraryRepository(Ref ref) => LibraryRepositoryImpl(
  ref.watch(mediaStoreDataSourceProvider),
  ref.watch(permissionGatewayProvider),
);

@riverpod
GetSongsUseCase getSongsUseCase(Ref ref) =>
    GetSongsUseCase(ref.watch(libraryRepositoryProvider));

@riverpod
GetAlbumsUseCase getAlbumsUseCase(Ref ref) =>
    GetAlbumsUseCase(ref.watch(libraryRepositoryProvider));

@riverpod
GetArtistsUseCase getArtistsUseCase(Ref ref) =>
    GetArtistsUseCase(ref.watch(libraryRepositoryProvider));

@riverpod
GetFoldersUseCase getFoldersUseCase(Ref ref) =>
    GetFoldersUseCase(ref.watch(libraryRepositoryProvider));

/// Throws `PermissionRequiredException`/`MediaStoreException` (per
/// `LibraryRepository`'s contract) — the Library page only watches this
/// once permission is already known to be granted (see `library_page.dart`),
/// but `LibraryRepositoryImpl` re-checks on every call regardless, per the
/// `library` spec's "Permission revoked mid-session" scenario. A manual
/// `ref.invalidate(songsProvider)` re-triggers a fresh scan (pull-to-refresh
/// / retry-after-error), per the spec's "Refresh/rescan is a MAY feature".
@riverpod
Future<List<Song>> songs(Ref ref) => ref.watch(getSongsUseCaseProvider)();

@riverpod
Future<List<Album>> albums(Ref ref) => ref.watch(getAlbumsUseCaseProvider)();

@riverpod
Future<List<Artist>> artists(Ref ref) => ref.watch(getArtistsUseCaseProvider)();

@riverpod
Future<List<LibraryFolder>> folders(Ref ref) =>
    ref.watch(getFoldersUseCaseProvider)();
