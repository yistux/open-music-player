// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kept alive: the live `just_audio` engine + its `MediaItem` tagging must
/// survive navigation away from the Player page (background-playback spec)
/// — an autoDispose provider would tear the engine down the moment the
/// Player page is popped.
///
/// `JustAudioDataSource.live()` constructs its own `just_audio` engine
/// internally (see that constructor's doc) — this provider never imports
/// `just_audio` itself, per ADR-002's single-file isolation.

@ProviderFor(justAudioDataSource)
final justAudioDataSourceProvider = JustAudioDataSourceProvider._();

/// Kept alive: the live `just_audio` engine + its `MediaItem` tagging must
/// survive navigation away from the Player page (background-playback spec)
/// — an autoDispose provider would tear the engine down the moment the
/// Player page is popped.
///
/// `JustAudioDataSource.live()` constructs its own `just_audio` engine
/// internally (see that constructor's doc) — this provider never imports
/// `just_audio` itself, per ADR-002's single-file isolation.

final class JustAudioDataSourceProvider
    extends
        $FunctionalProvider<
          JustAudioDataSource,
          JustAudioDataSource,
          JustAudioDataSource
        >
    with $Provider<JustAudioDataSource> {
  /// Kept alive: the live `just_audio` engine + its `MediaItem` tagging must
  /// survive navigation away from the Player page (background-playback spec)
  /// — an autoDispose provider would tear the engine down the moment the
  /// Player page is popped.
  ///
  /// `JustAudioDataSource.live()` constructs its own `just_audio` engine
  /// internally (see that constructor's doc) — this provider never imports
  /// `just_audio` itself, per ADR-002's single-file isolation.
  JustAudioDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'justAudioDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$justAudioDataSourceHash();

  @$internal
  @override
  $ProviderElement<JustAudioDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  JustAudioDataSource create(Ref ref) {
    return justAudioDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(JustAudioDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<JustAudioDataSource>(value),
    );
  }
}

String _$justAudioDataSourceHash() =>
    r'fff82c09d7226abfa4da9d5bb49e02f39f6cc623';

@ProviderFor(playerRepository)
final playerRepositoryProvider = PlayerRepositoryProvider._();

final class PlayerRepositoryProvider
    extends
        $FunctionalProvider<
          PlayerRepository,
          PlayerRepository,
          PlayerRepository
        >
    with $Provider<PlayerRepository> {
  PlayerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlayerRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlayerRepository create(Ref ref) {
    return playerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayerRepository>(value),
    );
  }
}

String _$playerRepositoryHash() => r'b436b58fd7641f301c48f944835ae12074b8a908';

/// Kept alive and seeded with `PlayerState.initial()` before forwarding
/// the repository's live stream — `JustAudioDataSource`'s stream only
/// emits on engine events, never an initial value on subscribe (confirmed
/// via source read, same as the Phase 2 `seekToNext()` finding). Without
/// this seed, any UI watching this provider would sit in `AsyncLoading`
/// indefinitely until the first playback event. A plain `async*`
/// generator does it with no `rxdart` dependency, matching Phase 2's
/// "no rxdart" choice for `JustAudioDataSource` itself.

@ProviderFor(playerState)
final playerStateProvider = PlayerStateProvider._();

/// Kept alive and seeded with `PlayerState.initial()` before forwarding
/// the repository's live stream — `JustAudioDataSource`'s stream only
/// emits on engine events, never an initial value on subscribe (confirmed
/// via source read, same as the Phase 2 `seekToNext()` finding). Without
/// this seed, any UI watching this provider would sit in `AsyncLoading`
/// indefinitely until the first playback event. A plain `async*`
/// generator does it with no `rxdart` dependency, matching Phase 2's
/// "no rxdart" choice for `JustAudioDataSource` itself.

final class PlayerStateProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlayerState>,
          PlayerState,
          Stream<PlayerState>
        >
    with $FutureModifier<PlayerState>, $StreamProvider<PlayerState> {
  /// Kept alive and seeded with `PlayerState.initial()` before forwarding
  /// the repository's live stream — `JustAudioDataSource`'s stream only
  /// emits on engine events, never an initial value on subscribe (confirmed
  /// via source read, same as the Phase 2 `seekToNext()` finding). Without
  /// this seed, any UI watching this provider would sit in `AsyncLoading`
  /// indefinitely until the first playback event. A plain `async*`
  /// generator does it with no `rxdart` dependency, matching Phase 2's
  /// "no rxdart" choice for `JustAudioDataSource` itself.
  PlayerStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerStateHash();

  @$internal
  @override
  $StreamProviderElement<PlayerState> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PlayerState> create(Ref ref) {
    return playerState(ref);
  }
}

String _$playerStateHash() => r'c8b6711f24d8f479f9686c918b84e8e6a8758745';

/// Started exactly once for the app's lifetime (watched from `main.dart`'s
/// `App` widget, which is always mounted) — a provider nobody ever reads
/// or watches is never constructed in Riverpod, so audio-focus handling
/// would silently never activate without that one eager watch.

@ProviderFor(audioFocusHandler)
final audioFocusHandlerProvider = AudioFocusHandlerProvider._();

/// Started exactly once for the app's lifetime (watched from `main.dart`'s
/// `App` widget, which is always mounted) — a provider nobody ever reads
/// or watches is never constructed in Riverpod, so audio-focus handling
/// would silently never activate without that one eager watch.

final class AudioFocusHandlerProvider
    extends
        $FunctionalProvider<
          AudioFocusHandler,
          AudioFocusHandler,
          AudioFocusHandler
        >
    with $Provider<AudioFocusHandler> {
  /// Started exactly once for the app's lifetime (watched from `main.dart`'s
  /// `App` widget, which is always mounted) — a provider nobody ever reads
  /// or watches is never constructed in Riverpod, so audio-focus handling
  /// would silently never activate without that one eager watch.
  AudioFocusHandlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioFocusHandlerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioFocusHandlerHash();

  @$internal
  @override
  $ProviderElement<AudioFocusHandler> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AudioFocusHandler create(Ref ref) {
    return audioFocusHandler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioFocusHandler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioFocusHandler>(value),
    );
  }
}

String _$audioFocusHandlerHash() => r'9c0c2e5ca8197e3e014b23895d5c95ef573ec20a';

@ProviderFor(loadQueueUseCase)
final loadQueueUseCaseProvider = LoadQueueUseCaseProvider._();

final class LoadQueueUseCaseProvider
    extends
        $FunctionalProvider<
          LoadQueueUseCase,
          LoadQueueUseCase,
          LoadQueueUseCase
        >
    with $Provider<LoadQueueUseCase> {
  LoadQueueUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loadQueueUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loadQueueUseCaseHash();

  @$internal
  @override
  $ProviderElement<LoadQueueUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LoadQueueUseCase create(Ref ref) {
    return loadQueueUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LoadQueueUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LoadQueueUseCase>(value),
    );
  }
}

String _$loadQueueUseCaseHash() => r'6951b73388cb3e606e9113e2700bd1707d001d02';

@ProviderFor(playUseCase)
final playUseCaseProvider = PlayUseCaseProvider._();

final class PlayUseCaseProvider
    extends $FunctionalProvider<PlayUseCase, PlayUseCase, PlayUseCase>
    with $Provider<PlayUseCase> {
  PlayUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playUseCaseHash();

  @$internal
  @override
  $ProviderElement<PlayUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlayUseCase create(Ref ref) {
    return playUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayUseCase>(value),
    );
  }
}

String _$playUseCaseHash() => r'9f680afe707ee32672f82b4f91bb4177df290048';

@ProviderFor(pauseUseCase)
final pauseUseCaseProvider = PauseUseCaseProvider._();

final class PauseUseCaseProvider
    extends $FunctionalProvider<PauseUseCase, PauseUseCase, PauseUseCase>
    with $Provider<PauseUseCase> {
  PauseUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pauseUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pauseUseCaseHash();

  @$internal
  @override
  $ProviderElement<PauseUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PauseUseCase create(Ref ref) {
    return pauseUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PauseUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PauseUseCase>(value),
    );
  }
}

String _$pauseUseCaseHash() => r'cb08d9351d00a6c30f2fa3277f0872521eb4ed2b';

@ProviderFor(nextUseCase)
final nextUseCaseProvider = NextUseCaseProvider._();

final class NextUseCaseProvider
    extends $FunctionalProvider<NextUseCase, NextUseCase, NextUseCase>
    with $Provider<NextUseCase> {
  NextUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextUseCaseHash();

  @$internal
  @override
  $ProviderElement<NextUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NextUseCase create(Ref ref) {
    return nextUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NextUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NextUseCase>(value),
    );
  }
}

String _$nextUseCaseHash() => r'e0a4525fd141c4434cd6f29bc4c17ceb1d7f80a2';

@ProviderFor(previousUseCase)
final previousUseCaseProvider = PreviousUseCaseProvider._();

final class PreviousUseCaseProvider
    extends
        $FunctionalProvider<PreviousUseCase, PreviousUseCase, PreviousUseCase>
    with $Provider<PreviousUseCase> {
  PreviousUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'previousUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$previousUseCaseHash();

  @$internal
  @override
  $ProviderElement<PreviousUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PreviousUseCase create(Ref ref) {
    return previousUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreviousUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreviousUseCase>(value),
    );
  }
}

String _$previousUseCaseHash() => r'84eca6e1d83f99fa3f03ad1c2bbf8ed9b490b82c';

@ProviderFor(seekUseCase)
final seekUseCaseProvider = SeekUseCaseProvider._();

final class SeekUseCaseProvider
    extends $FunctionalProvider<SeekUseCase, SeekUseCase, SeekUseCase>
    with $Provider<SeekUseCase> {
  SeekUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seekUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seekUseCaseHash();

  @$internal
  @override
  $ProviderElement<SeekUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeekUseCase create(Ref ref) {
    return seekUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeekUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeekUseCase>(value),
    );
  }
}

String _$seekUseCaseHash() => r'77c6fbfe461ab8d78b5f0463b7b7689e90c0f8d8';

@ProviderFor(setShuffleUseCase)
final setShuffleUseCaseProvider = SetShuffleUseCaseProvider._();

final class SetShuffleUseCaseProvider
    extends
        $FunctionalProvider<
          SetShuffleUseCase,
          SetShuffleUseCase,
          SetShuffleUseCase
        >
    with $Provider<SetShuffleUseCase> {
  SetShuffleUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setShuffleUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setShuffleUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetShuffleUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetShuffleUseCase create(Ref ref) {
    return setShuffleUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetShuffleUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetShuffleUseCase>(value),
    );
  }
}

String _$setShuffleUseCaseHash() => r'0de2ac7d382ff6f994f67dd3b9de659adc376306';

@ProviderFor(setRepeatModeUseCase)
final setRepeatModeUseCaseProvider = SetRepeatModeUseCaseProvider._();

final class SetRepeatModeUseCaseProvider
    extends
        $FunctionalProvider<
          SetRepeatModeUseCase,
          SetRepeatModeUseCase,
          SetRepeatModeUseCase
        >
    with $Provider<SetRepeatModeUseCase> {
  SetRepeatModeUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setRepeatModeUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setRepeatModeUseCaseHash();

  @$internal
  @override
  $ProviderElement<SetRepeatModeUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetRepeatModeUseCase create(Ref ref) {
    return setRepeatModeUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetRepeatModeUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetRepeatModeUseCase>(value),
    );
  }
}

String _$setRepeatModeUseCaseHash() =>
    r'f7f8871e92e1b45b67a661f27584dc58a267f132';

/// Lazily requests `POST_NOTIFICATIONS` exactly once per app session,
/// immediately before starting playback for the first time — per ADR-005
/// and design.md's Sequence Diagram ("requestNotifPerm... first play
/// only"). `state == null` means "not yet requested this session".
///
/// Kept alive deliberately: an autoDispose provider with no active
/// watchers can be torn down between two song taps (nothing permanently
/// watches this one, it's only read via `.notifier`), which would silently
/// re-prompt on every play and violate "first play only".

@ProviderFor(NotificationPermissionNotifier)
final notificationPermissionProvider =
    NotificationPermissionNotifierProvider._();

/// Lazily requests `POST_NOTIFICATIONS` exactly once per app session,
/// immediately before starting playback for the first time — per ADR-005
/// and design.md's Sequence Diagram ("requestNotifPerm... first play
/// only"). `state == null` means "not yet requested this session".
///
/// Kept alive deliberately: an autoDispose provider with no active
/// watchers can be torn down between two song taps (nothing permanently
/// watches this one, it's only read via `.notifier`), which would silently
/// re-prompt on every play and violate "first play only".
final class NotificationPermissionNotifierProvider
    extends
        $NotifierProvider<
          NotificationPermissionNotifier,
          AppPermissionStatus?
        > {
  /// Lazily requests `POST_NOTIFICATIONS` exactly once per app session,
  /// immediately before starting playback for the first time — per ADR-005
  /// and design.md's Sequence Diagram ("requestNotifPerm... first play
  /// only"). `state == null` means "not yet requested this session".
  ///
  /// Kept alive deliberately: an autoDispose provider with no active
  /// watchers can be torn down between two song taps (nothing permanently
  /// watches this one, it's only read via `.notifier`), which would silently
  /// re-prompt on every play and violate "first play only".
  NotificationPermissionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPermissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPermissionNotifierHash();

  @$internal
  @override
  NotificationPermissionNotifier create() => NotificationPermissionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPermissionStatus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPermissionStatus?>(value),
    );
  }
}

String _$notificationPermissionNotifierHash() =>
    r'fc23d026358b041d20a7ec485667edf7ace9be8f';

/// Lazily requests `POST_NOTIFICATIONS` exactly once per app session,
/// immediately before starting playback for the first time — per ADR-005
/// and design.md's Sequence Diagram ("requestNotifPerm... first play
/// only"). `state == null` means "not yet requested this session".
///
/// Kept alive deliberately: an autoDispose provider with no active
/// watchers can be torn down between two song taps (nothing permanently
/// watches this one, it's only read via `.notifier`), which would silently
/// re-prompt on every play and violate "first play only".

abstract class _$NotificationPermissionNotifier
    extends $Notifier<AppPermissionStatus?> {
  AppPermissionStatus? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppPermissionStatus?, AppPermissionStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppPermissionStatus?, AppPermissionStatus?>,
              AppPermissionStatus?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
