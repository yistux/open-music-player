// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `OnAudioQueryDataSource.live()` constructs its own `on_audio_query`
/// client internally (see that constructor's doc) — this provider never
/// imports `on_audio_query` itself, per ADR-001's single-file isolation.

@ProviderFor(mediaStoreDataSource)
final mediaStoreDataSourceProvider = MediaStoreDataSourceProvider._();

/// `OnAudioQueryDataSource.live()` constructs its own `on_audio_query`
/// client internally (see that constructor's doc) — this provider never
/// imports `on_audio_query` itself, per ADR-001's single-file isolation.

final class MediaStoreDataSourceProvider
    extends
        $FunctionalProvider<
          MediaStoreDataSource,
          MediaStoreDataSource,
          MediaStoreDataSource
        >
    with $Provider<MediaStoreDataSource> {
  /// `OnAudioQueryDataSource.live()` constructs its own `on_audio_query`
  /// client internally (see that constructor's doc) — this provider never
  /// imports `on_audio_query` itself, per ADR-001's single-file isolation.
  MediaStoreDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaStoreDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaStoreDataSourceHash();

  @$internal
  @override
  $ProviderElement<MediaStoreDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MediaStoreDataSource create(Ref ref) {
    return mediaStoreDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaStoreDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaStoreDataSource>(value),
    );
  }
}

String _$mediaStoreDataSourceHash() =>
    r'cc4cde88f34d013b0b6f8f42dd9f5f937297c149';

@ProviderFor(libraryRepository)
final libraryRepositoryProvider = LibraryRepositoryProvider._();

final class LibraryRepositoryProvider
    extends
        $FunctionalProvider<
          LibraryRepository,
          LibraryRepository,
          LibraryRepository
        >
    with $Provider<LibraryRepository> {
  LibraryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryRepositoryHash();

  @$internal
  @override
  $ProviderElement<LibraryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryRepository create(Ref ref) {
    return libraryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryRepository>(value),
    );
  }
}

String _$libraryRepositoryHash() => r'f415967f1eee9afeef8562cd9e816e2ed7342a1e';

@ProviderFor(getSongsUseCase)
final getSongsUseCaseProvider = GetSongsUseCaseProvider._();

final class GetSongsUseCaseProvider
    extends
        $FunctionalProvider<GetSongsUseCase, GetSongsUseCase, GetSongsUseCase>
    with $Provider<GetSongsUseCase> {
  GetSongsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getSongsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getSongsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetSongsUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetSongsUseCase create(Ref ref) {
    return getSongsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetSongsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetSongsUseCase>(value),
    );
  }
}

String _$getSongsUseCaseHash() => r'27f6ce32a9acf70a7af8ce7812896127e0b8d13e';

@ProviderFor(getAlbumsUseCase)
final getAlbumsUseCaseProvider = GetAlbumsUseCaseProvider._();

final class GetAlbumsUseCaseProvider
    extends
        $FunctionalProvider<
          GetAlbumsUseCase,
          GetAlbumsUseCase,
          GetAlbumsUseCase
        >
    with $Provider<GetAlbumsUseCase> {
  GetAlbumsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getAlbumsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getAlbumsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetAlbumsUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetAlbumsUseCase create(Ref ref) {
    return getAlbumsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetAlbumsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetAlbumsUseCase>(value),
    );
  }
}

String _$getAlbumsUseCaseHash() => r'b4ca32046a522482d88cdd62d811f57faf4c87f1';

@ProviderFor(getArtistsUseCase)
final getArtistsUseCaseProvider = GetArtistsUseCaseProvider._();

final class GetArtistsUseCaseProvider
    extends
        $FunctionalProvider<
          GetArtistsUseCase,
          GetArtistsUseCase,
          GetArtistsUseCase
        >
    with $Provider<GetArtistsUseCase> {
  GetArtistsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getArtistsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getArtistsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetArtistsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetArtistsUseCase create(Ref ref) {
    return getArtistsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetArtistsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetArtistsUseCase>(value),
    );
  }
}

String _$getArtistsUseCaseHash() => r'0d2ef951c9fc593851bdc76f9c134000f6ff88d8';

@ProviderFor(getFoldersUseCase)
final getFoldersUseCaseProvider = GetFoldersUseCaseProvider._();

final class GetFoldersUseCaseProvider
    extends
        $FunctionalProvider<
          GetFoldersUseCase,
          GetFoldersUseCase,
          GetFoldersUseCase
        >
    with $Provider<GetFoldersUseCase> {
  GetFoldersUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getFoldersUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getFoldersUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetFoldersUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetFoldersUseCase create(Ref ref) {
    return getFoldersUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetFoldersUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetFoldersUseCase>(value),
    );
  }
}

String _$getFoldersUseCaseHash() => r'5c3a68dde1e90c60354ed5426394ec1141c0230c';

/// Throws `PermissionRequiredException`/`MediaStoreException` (per
/// `LibraryRepository`'s contract) — the Library page only watches this
/// once permission is already known to be granted (see `library_page.dart`),
/// but `LibraryRepositoryImpl` re-checks on every call regardless, per the
/// `library` spec's "Permission revoked mid-session" scenario. A manual
/// `ref.invalidate(songsProvider)` re-triggers a fresh scan (pull-to-refresh
/// / retry-after-error), per the spec's "Refresh/rescan is a MAY feature".

@ProviderFor(songs)
final songsProvider = SongsProvider._();

/// Throws `PermissionRequiredException`/`MediaStoreException` (per
/// `LibraryRepository`'s contract) — the Library page only watches this
/// once permission is already known to be granted (see `library_page.dart`),
/// but `LibraryRepositoryImpl` re-checks on every call regardless, per the
/// `library` spec's "Permission revoked mid-session" scenario. A manual
/// `ref.invalidate(songsProvider)` re-triggers a fresh scan (pull-to-refresh
/// / retry-after-error), per the spec's "Refresh/rescan is a MAY feature".

final class SongsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Song>>,
          List<Song>,
          FutureOr<List<Song>>
        >
    with $FutureModifier<List<Song>>, $FutureProvider<List<Song>> {
  /// Throws `PermissionRequiredException`/`MediaStoreException` (per
  /// `LibraryRepository`'s contract) — the Library page only watches this
  /// once permission is already known to be granted (see `library_page.dart`),
  /// but `LibraryRepositoryImpl` re-checks on every call regardless, per the
  /// `library` spec's "Permission revoked mid-session" scenario. A manual
  /// `ref.invalidate(songsProvider)` re-triggers a fresh scan (pull-to-refresh
  /// / retry-after-error), per the spec's "Refresh/rescan is a MAY feature".
  SongsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'songsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$songsHash();

  @$internal
  @override
  $FutureProviderElement<List<Song>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Song>> create(Ref ref) {
    return songs(ref);
  }
}

String _$songsHash() => r'3257c510d8818072b4cdfd4bc7037da02760f1d8';

@ProviderFor(albums)
final albumsProvider = AlbumsProvider._();

final class AlbumsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Album>>,
          List<Album>,
          FutureOr<List<Album>>
        >
    with $FutureModifier<List<Album>>, $FutureProvider<List<Album>> {
  AlbumsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'albumsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$albumsHash();

  @$internal
  @override
  $FutureProviderElement<List<Album>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Album>> create(Ref ref) {
    return albums(ref);
  }
}

String _$albumsHash() => r'334db22a18166d27b4663589c48c31be4c4ad222';

@ProviderFor(artists)
final artistsProvider = ArtistsProvider._();

final class ArtistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Artist>>,
          List<Artist>,
          FutureOr<List<Artist>>
        >
    with $FutureModifier<List<Artist>>, $FutureProvider<List<Artist>> {
  ArtistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artistsHash();

  @$internal
  @override
  $FutureProviderElement<List<Artist>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Artist>> create(Ref ref) {
    return artists(ref);
  }
}

String _$artistsHash() => r'f914bb8c2db1085dddbda90e4c80552d22f3acce';

@ProviderFor(folders)
final foldersProvider = FoldersProvider._();

final class FoldersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibraryFolder>>,
          List<LibraryFolder>,
          FutureOr<List<LibraryFolder>>
        >
    with
        $FutureModifier<List<LibraryFolder>>,
        $FutureProvider<List<LibraryFolder>> {
  FoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'foldersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$foldersHash();

  @$internal
  @override
  $FutureProviderElement<List<LibraryFolder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LibraryFolder>> create(Ref ref) {
    return folders(ref);
  }
}

String _$foldersHash() => r'6830216c62ab5ca257717c2a41a1e7074b4429de';
