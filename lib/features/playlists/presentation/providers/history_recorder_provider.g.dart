// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_recorder_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Task 4.9 (folds in Phase 3's descoped history-recording wiring):
/// listens to [playerStateProvider] transitions and calls
/// `recordPlaybackUseCase` at most ONCE per song, the moment the spec's
/// qualifying threshold is first crossed — never on every state emission.
///
/// Must be watched eagerly from somewhere always-mounted (`main.dart`'s
/// `App`, same pattern as `audioFocusHandlerProvider`) — a keepAlive
/// provider nobody ever reads/watches is never constructed by Riverpod, so
/// this listener would silently never activate otherwise.
///
/// **Why the threshold math is duplicated here** (not reused from
/// `PlaylistsRepositoryImpl.recordPlayback`, which has the authoritative
/// copy): this change's scope explicitly excludes touching already-applied
/// Phase 1-3 files' logic. Calling `recordPlaybackUseCase` unconditionally
/// on every emission and relying on the repository's own no-op-below-
/// threshold behavior does NOT work here — once a song crosses the
/// threshold, every later emission (e.g. each position tick) would ALSO
/// satisfy "played >= threshold" and the repository would call
/// `recordHistoryEntry` again on each one, since that datasource method
/// "always records unconditionally once called" (per its own contract).
/// This listener needs its own crossing-detection to fire exactly once —
/// duplicating the pure threshold formula is the price of not touching
/// `playlists_repository_impl.dart`. If a future change touches that file
/// anyway, extracting this into a shared `PlaybackThreshold` helper would
/// be the natural follow-up cleanup.

@ProviderFor(historyRecorder)
final historyRecorderProvider = HistoryRecorderProvider._();

/// Task 4.9 (folds in Phase 3's descoped history-recording wiring):
/// listens to [playerStateProvider] transitions and calls
/// `recordPlaybackUseCase` at most ONCE per song, the moment the spec's
/// qualifying threshold is first crossed — never on every state emission.
///
/// Must be watched eagerly from somewhere always-mounted (`main.dart`'s
/// `App`, same pattern as `audioFocusHandlerProvider`) — a keepAlive
/// provider nobody ever reads/watches is never constructed by Riverpod, so
/// this listener would silently never activate otherwise.
///
/// **Why the threshold math is duplicated here** (not reused from
/// `PlaylistsRepositoryImpl.recordPlayback`, which has the authoritative
/// copy): this change's scope explicitly excludes touching already-applied
/// Phase 1-3 files' logic. Calling `recordPlaybackUseCase` unconditionally
/// on every emission and relying on the repository's own no-op-below-
/// threshold behavior does NOT work here — once a song crosses the
/// threshold, every later emission (e.g. each position tick) would ALSO
/// satisfy "played >= threshold" and the repository would call
/// `recordHistoryEntry` again on each one, since that datasource method
/// "always records unconditionally once called" (per its own contract).
/// This listener needs its own crossing-detection to fire exactly once —
/// duplicating the pure threshold formula is the price of not touching
/// `playlists_repository_impl.dart`. If a future change touches that file
/// anyway, extracting this into a shared `PlaybackThreshold` helper would
/// be the natural follow-up cleanup.

final class HistoryRecorderProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Task 4.9 (folds in Phase 3's descoped history-recording wiring):
  /// listens to [playerStateProvider] transitions and calls
  /// `recordPlaybackUseCase` at most ONCE per song, the moment the spec's
  /// qualifying threshold is first crossed — never on every state emission.
  ///
  /// Must be watched eagerly from somewhere always-mounted (`main.dart`'s
  /// `App`, same pattern as `audioFocusHandlerProvider`) — a keepAlive
  /// provider nobody ever reads/watches is never constructed by Riverpod, so
  /// this listener would silently never activate otherwise.
  ///
  /// **Why the threshold math is duplicated here** (not reused from
  /// `PlaylistsRepositoryImpl.recordPlayback`, which has the authoritative
  /// copy): this change's scope explicitly excludes touching already-applied
  /// Phase 1-3 files' logic. Calling `recordPlaybackUseCase` unconditionally
  /// on every emission and relying on the repository's own no-op-below-
  /// threshold behavior does NOT work here — once a song crosses the
  /// threshold, every later emission (e.g. each position tick) would ALSO
  /// satisfy "played >= threshold" and the repository would call
  /// `recordHistoryEntry` again on each one, since that datasource method
  /// "always records unconditionally once called" (per its own contract).
  /// This listener needs its own crossing-detection to fire exactly once —
  /// duplicating the pure threshold formula is the price of not touching
  /// `playlists_repository_impl.dart`. If a future change touches that file
  /// anyway, extracting this into a shared `PlaybackThreshold` helper would
  /// be the natural follow-up cleanup.
  HistoryRecorderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyRecorderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyRecorderHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return historyRecorder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$historyRecorderHash() => r'f77767c489b4827f362eec87bacd41cd8b4b872d';
