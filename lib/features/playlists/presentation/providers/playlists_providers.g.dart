// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlists_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kept alive: a single `drift` connection for the app's lifetime, per
/// `AppDatabase`'s own `LazyDatabase`-backed design (opens once, lazily,
/// on first query).

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Kept alive: a single `drift` connection for the app's lifetime, per
/// `AppDatabase`'s own `LazyDatabase`-backed design (opens once, lazily,
/// on first query).

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Kept alive: a single `drift` connection for the app's lifetime, per
  /// `AppDatabase`'s own `LazyDatabase`-backed design (opens once, lazily,
  /// on first query).
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';

@ProviderFor(playlistsRepository)
final playlistsRepositoryProvider = PlaylistsRepositoryProvider._();

final class PlaylistsRepositoryProvider
    extends
        $FunctionalProvider<
          PlaylistsRepository,
          PlaylistsRepository,
          PlaylistsRepository
        >
    with $Provider<PlaylistsRepository> {
  PlaylistsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistsRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlaylistsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaylistsRepository create(Ref ref) {
    return playlistsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaylistsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaylistsRepository>(value),
    );
  }
}

String _$playlistsRepositoryHash() =>
    r'629b2c5a9723f331414e13deda9984b6e05520a4';

@ProviderFor(toggleFavoriteUseCase)
final toggleFavoriteUseCaseProvider = ToggleFavoriteUseCaseProvider._();

final class ToggleFavoriteUseCaseProvider
    extends
        $FunctionalProvider<
          ToggleFavoriteUseCase,
          ToggleFavoriteUseCase,
          ToggleFavoriteUseCase
        >
    with $Provider<ToggleFavoriteUseCase> {
  ToggleFavoriteUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'toggleFavoriteUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toggleFavoriteUseCaseHash();

  @$internal
  @override
  $ProviderElement<ToggleFavoriteUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ToggleFavoriteUseCase create(Ref ref) {
    return toggleFavoriteUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToggleFavoriteUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToggleFavoriteUseCase>(value),
    );
  }
}

String _$toggleFavoriteUseCaseHash() =>
    r'ae7417b7feade447f9c01ebd42835a50347b0c3d';

@ProviderFor(createPlaylistUseCase)
final createPlaylistUseCaseProvider = CreatePlaylistUseCaseProvider._();

final class CreatePlaylistUseCaseProvider
    extends
        $FunctionalProvider<
          CreatePlaylistUseCase,
          CreatePlaylistUseCase,
          CreatePlaylistUseCase
        >
    with $Provider<CreatePlaylistUseCase> {
  CreatePlaylistUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createPlaylistUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createPlaylistUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreatePlaylistUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreatePlaylistUseCase create(Ref ref) {
    return createPlaylistUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreatePlaylistUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreatePlaylistUseCase>(value),
    );
  }
}

String _$createPlaylistUseCaseHash() =>
    r'9cee47812550113cf19aaf071f518e46aace87d9';

@ProviderFor(deletePlaylistUseCase)
final deletePlaylistUseCaseProvider = DeletePlaylistUseCaseProvider._();

final class DeletePlaylistUseCaseProvider
    extends
        $FunctionalProvider<
          DeletePlaylistUseCase,
          DeletePlaylistUseCase,
          DeletePlaylistUseCase
        >
    with $Provider<DeletePlaylistUseCase> {
  DeletePlaylistUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deletePlaylistUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deletePlaylistUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeletePlaylistUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeletePlaylistUseCase create(Ref ref) {
    return deletePlaylistUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeletePlaylistUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeletePlaylistUseCase>(value),
    );
  }
}

String _$deletePlaylistUseCaseHash() =>
    r'66353a953f579f43bcf51cbc43d2bbe819edaf04';

@ProviderFor(addSongToPlaylistUseCase)
final addSongToPlaylistUseCaseProvider = AddSongToPlaylistUseCaseProvider._();

final class AddSongToPlaylistUseCaseProvider
    extends
        $FunctionalProvider<
          AddSongToPlaylistUseCase,
          AddSongToPlaylistUseCase,
          AddSongToPlaylistUseCase
        >
    with $Provider<AddSongToPlaylistUseCase> {
  AddSongToPlaylistUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addSongToPlaylistUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addSongToPlaylistUseCaseHash();

  @$internal
  @override
  $ProviderElement<AddSongToPlaylistUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AddSongToPlaylistUseCase create(Ref ref) {
    return addSongToPlaylistUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddSongToPlaylistUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddSongToPlaylistUseCase>(value),
    );
  }
}

String _$addSongToPlaylistUseCaseHash() =>
    r'7a6b17ad600b86ccf2211a814b232593858661ef';

@ProviderFor(removeSongFromPlaylistUseCase)
final removeSongFromPlaylistUseCaseProvider =
    RemoveSongFromPlaylistUseCaseProvider._();

final class RemoveSongFromPlaylistUseCaseProvider
    extends
        $FunctionalProvider<
          RemoveSongFromPlaylistUseCase,
          RemoveSongFromPlaylistUseCase,
          RemoveSongFromPlaylistUseCase
        >
    with $Provider<RemoveSongFromPlaylistUseCase> {
  RemoveSongFromPlaylistUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'removeSongFromPlaylistUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$removeSongFromPlaylistUseCaseHash();

  @$internal
  @override
  $ProviderElement<RemoveSongFromPlaylistUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemoveSongFromPlaylistUseCase create(Ref ref) {
    return removeSongFromPlaylistUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoveSongFromPlaylistUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoveSongFromPlaylistUseCase>(
        value,
      ),
    );
  }
}

String _$removeSongFromPlaylistUseCaseHash() =>
    r'749e45872c049b4b4342a95d600abd4e6070909e';

@ProviderFor(reorderPlaylistSongUseCase)
final reorderPlaylistSongUseCaseProvider =
    ReorderPlaylistSongUseCaseProvider._();

final class ReorderPlaylistSongUseCaseProvider
    extends
        $FunctionalProvider<
          ReorderPlaylistSongUseCase,
          ReorderPlaylistSongUseCase,
          ReorderPlaylistSongUseCase
        >
    with $Provider<ReorderPlaylistSongUseCase> {
  ReorderPlaylistSongUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reorderPlaylistSongUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reorderPlaylistSongUseCaseHash();

  @$internal
  @override
  $ProviderElement<ReorderPlaylistSongUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReorderPlaylistSongUseCase create(Ref ref) {
    return reorderPlaylistSongUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReorderPlaylistSongUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReorderPlaylistSongUseCase>(value),
    );
  }
}

String _$reorderPlaylistSongUseCaseHash() =>
    r'68d69bb9107e9604c6a1bc1139fc05335d2c1df3';

@ProviderFor(recordPlaybackUseCase)
final recordPlaybackUseCaseProvider = RecordPlaybackUseCaseProvider._();

final class RecordPlaybackUseCaseProvider
    extends
        $FunctionalProvider<
          RecordPlaybackUseCase,
          RecordPlaybackUseCase,
          RecordPlaybackUseCase
        >
    with $Provider<RecordPlaybackUseCase> {
  RecordPlaybackUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordPlaybackUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordPlaybackUseCaseHash();

  @$internal
  @override
  $ProviderElement<RecordPlaybackUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecordPlaybackUseCase create(Ref ref) {
    return recordPlaybackUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecordPlaybackUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecordPlaybackUseCase>(value),
    );
  }
}

String _$recordPlaybackUseCaseHash() =>
    r'c9c489d60905b0047907e55d5c600c6dad488bce';

@ProviderFor(watchFavoriteSongIdsUseCase)
final watchFavoriteSongIdsUseCaseProvider =
    WatchFavoriteSongIdsUseCaseProvider._();

final class WatchFavoriteSongIdsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchFavoriteSongIdsUseCase,
          WatchFavoriteSongIdsUseCase,
          WatchFavoriteSongIdsUseCase
        >
    with $Provider<WatchFavoriteSongIdsUseCase> {
  WatchFavoriteSongIdsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchFavoriteSongIdsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchFavoriteSongIdsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchFavoriteSongIdsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchFavoriteSongIdsUseCase create(Ref ref) {
    return watchFavoriteSongIdsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchFavoriteSongIdsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchFavoriteSongIdsUseCase>(value),
    );
  }
}

String _$watchFavoriteSongIdsUseCaseHash() =>
    r'35875cc65557796f3e61ca41ed52a5a3b7ad1f4e';

@ProviderFor(watchPlaylistsUseCase)
final watchPlaylistsUseCaseProvider = WatchPlaylistsUseCaseProvider._();

final class WatchPlaylistsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchPlaylistsUseCase,
          WatchPlaylistsUseCase,
          WatchPlaylistsUseCase
        >
    with $Provider<WatchPlaylistsUseCase> {
  WatchPlaylistsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchPlaylistsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchPlaylistsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchPlaylistsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchPlaylistsUseCase create(Ref ref) {
    return watchPlaylistsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchPlaylistsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchPlaylistsUseCase>(value),
    );
  }
}

String _$watchPlaylistsUseCaseHash() =>
    r'8457ab47ed65b879625ed8100fe9e338ccc51ffd';

@ProviderFor(watchPlaylistSongIdsUseCase)
final watchPlaylistSongIdsUseCaseProvider =
    WatchPlaylistSongIdsUseCaseProvider._();

final class WatchPlaylistSongIdsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchPlaylistSongIdsUseCase,
          WatchPlaylistSongIdsUseCase,
          WatchPlaylistSongIdsUseCase
        >
    with $Provider<WatchPlaylistSongIdsUseCase> {
  WatchPlaylistSongIdsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchPlaylistSongIdsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchPlaylistSongIdsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchPlaylistSongIdsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchPlaylistSongIdsUseCase create(Ref ref) {
    return watchPlaylistSongIdsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchPlaylistSongIdsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchPlaylistSongIdsUseCase>(value),
    );
  }
}

String _$watchPlaylistSongIdsUseCaseHash() =>
    r'0465f9dc41b37656995a47076b49cc4ec24389f3';

@ProviderFor(watchHistorySongIdsUseCase)
final watchHistorySongIdsUseCaseProvider =
    WatchHistorySongIdsUseCaseProvider._();

final class WatchHistorySongIdsUseCaseProvider
    extends
        $FunctionalProvider<
          WatchHistorySongIdsUseCase,
          WatchHistorySongIdsUseCase,
          WatchHistorySongIdsUseCase
        >
    with $Provider<WatchHistorySongIdsUseCase> {
  WatchHistorySongIdsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchHistorySongIdsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchHistorySongIdsUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchHistorySongIdsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchHistorySongIdsUseCase create(Ref ref) {
    return watchHistorySongIdsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchHistorySongIdsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchHistorySongIdsUseCase>(value),
    );
  }
}

String _$watchHistorySongIdsUseCaseHash() =>
    r'd7362ddb07d00659561c5c556b10c9cae89b6a03';

@ProviderFor(favorites)
final favoritesProvider = FavoritesProvider._();

final class FavoritesProvider
    extends
        $FunctionalProvider<AsyncValue<Set<int>>, Set<int>, Stream<Set<int>>>
    with $FutureModifier<Set<int>>, $StreamProvider<Set<int>> {
  FavoritesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesHash();

  @$internal
  @override
  $StreamProviderElement<Set<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Set<int>> create(Ref ref) {
    return favorites(ref);
  }
}

String _$favoritesHash() => r'9f59cbdf2814f5dbfa5f45b59494f28e8da52b2b';

/// Kept alive (unlike most `@riverpod` streams here): `SongListView`'s
/// "Add to playlist" dialog reads this via a bare `ref.read(...future)`
/// from a tap handler, with nothing else watching it at that moment.
/// Found empirically on a real API 36 emulator: with plain `autoDispose`,
/// `NativeDatabase.createInBackground`'s background-isolate round trip for
/// the underlying drift `.watch()` query's first emission is slow enough
/// that the autoDispose GC fires and tears the provider down mid-flight,
/// throwing "provider was disposed during loading state, yet no value
/// could be emitted" — silently swallowed by that dialog's `catchError`
/// into a false "no playlists yet", even with playlists genuinely present
/// in the database. Same fix category as [appDatabaseProvider]/
/// [playlistsRepositoryProvider] above.

@ProviderFor(playlists)
final playlistsProvider = PlaylistsProvider._();

/// Kept alive (unlike most `@riverpod` streams here): `SongListView`'s
/// "Add to playlist" dialog reads this via a bare `ref.read(...future)`
/// from a tap handler, with nothing else watching it at that moment.
/// Found empirically on a real API 36 emulator: with plain `autoDispose`,
/// `NativeDatabase.createInBackground`'s background-isolate round trip for
/// the underlying drift `.watch()` query's first emission is slow enough
/// that the autoDispose GC fires and tears the provider down mid-flight,
/// throwing "provider was disposed during loading state, yet no value
/// could be emitted" — silently swallowed by that dialog's `catchError`
/// into a false "no playlists yet", even with playlists genuinely present
/// in the database. Same fix category as [appDatabaseProvider]/
/// [playlistsRepositoryProvider] above.

final class PlaylistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Playlist>>,
          List<Playlist>,
          Stream<List<Playlist>>
        >
    with $FutureModifier<List<Playlist>>, $StreamProvider<List<Playlist>> {
  /// Kept alive (unlike most `@riverpod` streams here): `SongListView`'s
  /// "Add to playlist" dialog reads this via a bare `ref.read(...future)`
  /// from a tap handler, with nothing else watching it at that moment.
  /// Found empirically on a real API 36 emulator: with plain `autoDispose`,
  /// `NativeDatabase.createInBackground`'s background-isolate round trip for
  /// the underlying drift `.watch()` query's first emission is slow enough
  /// that the autoDispose GC fires and tears the provider down mid-flight,
  /// throwing "provider was disposed during loading state, yet no value
  /// could be emitted" — silently swallowed by that dialog's `catchError`
  /// into a false "no playlists yet", even with playlists genuinely present
  /// in the database. Same fix category as [appDatabaseProvider]/
  /// [playlistsRepositoryProvider] above.
  PlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistsHash();

  @$internal
  @override
  $StreamProviderElement<List<Playlist>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Playlist>> create(Ref ref) {
    return playlists(ref);
  }
}

String _$playlistsHash() => r'd07773e53de19f4edccc45bb72947e5ffd4b0896';

/// `riverpod_generator` turns the extra [playlistId] parameter into a
/// family provider automatically (`watchPlaylistSongIdsProvider(id)`).

@ProviderFor(watchPlaylistSongIds)
final watchPlaylistSongIdsProvider = WatchPlaylistSongIdsFamily._();

/// `riverpod_generator` turns the extra [playlistId] parameter into a
/// family provider automatically (`watchPlaylistSongIdsProvider(id)`).

final class WatchPlaylistSongIdsProvider
    extends
        $FunctionalProvider<AsyncValue<List<int>>, List<int>, Stream<List<int>>>
    with $FutureModifier<List<int>>, $StreamProvider<List<int>> {
  /// `riverpod_generator` turns the extra [playlistId] parameter into a
  /// family provider automatically (`watchPlaylistSongIdsProvider(id)`).
  WatchPlaylistSongIdsProvider._({
    required WatchPlaylistSongIdsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'watchPlaylistSongIdsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$watchPlaylistSongIdsHash();

  @override
  String toString() {
    return r'watchPlaylistSongIdsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<int>> create(Ref ref) {
    final argument = this.argument as int;
    return watchPlaylistSongIds(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WatchPlaylistSongIdsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchPlaylistSongIdsHash() =>
    r'fe5a967de2594c8b1c671015f9c615cd84626e54';

/// `riverpod_generator` turns the extra [playlistId] parameter into a
/// family provider automatically (`watchPlaylistSongIdsProvider(id)`).

final class WatchPlaylistSongIdsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<int>>, int> {
  WatchPlaylistSongIdsFamily._()
    : super(
        retry: null,
        name: r'watchPlaylistSongIdsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `riverpod_generator` turns the extra [playlistId] parameter into a
  /// family provider automatically (`watchPlaylistSongIdsProvider(id)`).

  WatchPlaylistSongIdsProvider call(int playlistId) =>
      WatchPlaylistSongIdsProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'watchPlaylistSongIdsProvider';
}

@ProviderFor(history)
final historyProvider = HistoryProvider._();

final class HistoryProvider
    extends
        $FunctionalProvider<AsyncValue<List<int>>, List<int>, Stream<List<int>>>
    with $FutureModifier<List<int>>, $StreamProvider<List<int>> {
  HistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyHash();

  @$internal
  @override
  $StreamProviderElement<List<int>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<int>> create(Ref ref) {
    return history(ref);
  }
}

String _$historyHash() => r'cfbee31516682cb87dac75291bf12724b960c37e';

/// Joins favorite song ids with the full library listing so the UI can
/// show titles/artists, not bare ids. Deliberately `ref.watch` (not
/// `ref.watch(...future)`) on [favoritesProvider] — watching `.future` on
/// a `StreamProvider` only resolves its FIRST emission and does NOT
/// re-trigger on later ones, a known Riverpod gotcha; watching the
/// `AsyncValue` directly re-runs this provider on every favorites change.
///
/// Per the `playlists` spec's "Favorited song deleted from device"
/// scenario: a favorite id with no matching song is simply absent from
/// the intersection below (the "omit it" implementation choice).

@ProviderFor(favoriteSongs)
final favoriteSongsProvider = FavoriteSongsProvider._();

/// Joins favorite song ids with the full library listing so the UI can
/// show titles/artists, not bare ids. Deliberately `ref.watch` (not
/// `ref.watch(...future)`) on [favoritesProvider] — watching `.future` on
/// a `StreamProvider` only resolves its FIRST emission and does NOT
/// re-trigger on later ones, a known Riverpod gotcha; watching the
/// `AsyncValue` directly re-runs this provider on every favorites change.
///
/// Per the `playlists` spec's "Favorited song deleted from device"
/// scenario: a favorite id with no matching song is simply absent from
/// the intersection below (the "omit it" implementation choice).

final class FavoriteSongsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Song>>,
          List<Song>,
          FutureOr<List<Song>>
        >
    with $FutureModifier<List<Song>>, $FutureProvider<List<Song>> {
  /// Joins favorite song ids with the full library listing so the UI can
  /// show titles/artists, not bare ids. Deliberately `ref.watch` (not
  /// `ref.watch(...future)`) on [favoritesProvider] — watching `.future` on
  /// a `StreamProvider` only resolves its FIRST emission and does NOT
  /// re-trigger on later ones, a known Riverpod gotcha; watching the
  /// `AsyncValue` directly re-runs this provider on every favorites change.
  ///
  /// Per the `playlists` spec's "Favorited song deleted from device"
  /// scenario: a favorite id with no matching song is simply absent from
  /// the intersection below (the "omit it" implementation choice).
  FavoriteSongsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteSongsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteSongsHash();

  @$internal
  @override
  $FutureProviderElement<List<Song>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Song>> create(Ref ref) {
    return favoriteSongs(ref);
  }
}

String _$favoriteSongsHash() => r'7ef8550ff34f377bafb9178ec06320a74d47014d';

/// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
/// joins a playlist's ordered song ids with the full library listing, so
/// `PlaylistDetailPage` can render titles/artists in position order
/// without re-querying MediaStore itself. Same join pattern/gotcha as
/// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
/// re-runs on every reorder/add/remove, not just the first emission.

@ProviderFor(playlistSongs)
final playlistSongsProvider = PlaylistSongsFamily._();

/// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
/// joins a playlist's ordered song ids with the full library listing, so
/// `PlaylistDetailPage` can render titles/artists in position order
/// without re-querying MediaStore itself. Same join pattern/gotcha as
/// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
/// re-runs on every reorder/add/remove, not just the first emission.

final class PlaylistSongsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Song>>,
          List<Song>,
          FutureOr<List<Song>>
        >
    with $FutureModifier<List<Song>>, $FutureProvider<List<Song>> {
  /// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
  /// joins a playlist's ordered song ids with the full library listing, so
  /// `PlaylistDetailPage` can render titles/artists in position order
  /// without re-querying MediaStore itself. Same join pattern/gotcha as
  /// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
  /// re-runs on every reorder/add/remove, not just the first emission.
  PlaylistSongsProvider._({
    required PlaylistSongsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'playlistSongsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistSongsHash();

  @override
  String toString() {
    return r'playlistSongsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Song>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Song>> create(Ref ref) {
    final argument = this.argument as int;
    return playlistSongs(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistSongsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistSongsHash() => r'64c1f2e7af360b87ae7393f6e9229cb54704a0d4';

/// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
/// joins a playlist's ordered song ids with the full library listing, so
/// `PlaylistDetailPage` can render titles/artists in position order
/// without re-querying MediaStore itself. Same join pattern/gotcha as
/// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
/// re-runs on every reorder/add/remove, not just the first emission.

final class PlaylistSongsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Song>>, int> {
  PlaylistSongsFamily._()
    : super(
        retry: null,
        name: r'playlistSongsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Task 4.8 (folds in Phase 3's descoped playlist song-membership UI):
  /// joins a playlist's ordered song ids with the full library listing, so
  /// `PlaylistDetailPage` can render titles/artists in position order
  /// without re-querying MediaStore itself. Same join pattern/gotcha as
  /// [favoriteSongs] — `ref.watch` (not `.future`) on the ids stream so this
  /// re-runs on every reorder/add/remove, not just the first emission.

  PlaylistSongsProvider call(int playlistId) =>
      PlaylistSongsProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistSongsProvider';
}
