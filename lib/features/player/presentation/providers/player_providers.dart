import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/permissions/domain/entities/app_permission_status.dart';
import '../../../../core/permissions/presentation/providers/permission_providers.dart';
import '../../data/datasources/audio_focus_handler.dart';
import '../../data/datasources/just_audio_datasource.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/repositories/player_repository.dart';
import '../../domain/usecases/load_queue_usecase.dart';
import '../../domain/usecases/next_usecase.dart';
import '../../domain/usecases/pause_usecase.dart';
import '../../domain/usecases/play_usecase.dart';
import '../../domain/usecases/previous_usecase.dart';
import '../../domain/usecases/seek_usecase.dart';
import '../../domain/usecases/set_repeat_mode_usecase.dart';
import '../../domain/usecases/set_shuffle_usecase.dart';

part 'player_providers.g.dart';

/// Kept alive: the live `just_audio` engine + its `MediaItem` tagging must
/// survive navigation away from the Player page (background-playback spec)
/// — an autoDispose provider would tear the engine down the moment the
/// Player page is popped.
///
/// `JustAudioDataSource.live()` constructs its own `just_audio` engine
/// internally (see that constructor's doc) — this provider never imports
/// `just_audio` itself, per ADR-002's single-file isolation.
@Riverpod(keepAlive: true)
JustAudioDataSource justAudioDataSource(Ref ref) {
  final dataSource = JustAudioDataSource.live();
  ref.onDispose(dataSource.dispose);
  return dataSource;
}

@Riverpod(keepAlive: true)
PlayerRepository playerRepository(Ref ref) =>
    PlayerRepositoryImpl(ref.watch(justAudioDataSourceProvider));

/// Kept alive and seeded with `PlayerState.initial()` before forwarding
/// the repository's live stream — `JustAudioDataSource`'s stream only
/// emits on engine events, never an initial value on subscribe (confirmed
/// via source read, same as the Phase 2 `seekToNext()` finding). Without
/// this seed, any UI watching this provider would sit in `AsyncLoading`
/// indefinitely until the first playback event. A plain `async*`
/// generator does it with no `rxdart` dependency, matching Phase 2's
/// "no rxdart" choice for `JustAudioDataSource` itself.
@Riverpod(keepAlive: true)
Stream<PlayerState> playerState(Ref ref) async* {
  yield const PlayerState.initial();
  yield* ref.watch(playerRepositoryProvider).stateStream;
}

/// Started exactly once for the app's lifetime (watched from `main.dart`'s
/// `App` widget, which is always mounted) — a provider nobody ever reads
/// or watches is never constructed in Riverpod, so audio-focus handling
/// would silently never activate without that one eager watch.
@Riverpod(keepAlive: true)
AudioFocusHandler audioFocusHandler(Ref ref) {
  final handler = AudioFocusHandler(
    () => ref.read(playerRepositoryProvider).pause(),
  );
  unawaited(handler.init());
  ref.onDispose(handler.dispose);
  return handler;
}

@riverpod
LoadQueueUseCase loadQueueUseCase(Ref ref) =>
    LoadQueueUseCase(ref.watch(playerRepositoryProvider));

@riverpod
PlayUseCase playUseCase(Ref ref) =>
    PlayUseCase(ref.watch(playerRepositoryProvider));

@riverpod
PauseUseCase pauseUseCase(Ref ref) =>
    PauseUseCase(ref.watch(playerRepositoryProvider));

@riverpod
NextUseCase nextUseCase(Ref ref) =>
    NextUseCase(ref.watch(playerRepositoryProvider));

@riverpod
PreviousUseCase previousUseCase(Ref ref) =>
    PreviousUseCase(ref.watch(playerRepositoryProvider));

@riverpod
SeekUseCase seekUseCase(Ref ref) =>
    SeekUseCase(ref.watch(playerRepositoryProvider));

@riverpod
SetShuffleUseCase setShuffleUseCase(Ref ref) =>
    SetShuffleUseCase(ref.watch(playerRepositoryProvider));

@riverpod
SetRepeatModeUseCase setRepeatModeUseCase(Ref ref) =>
    SetRepeatModeUseCase(ref.watch(playerRepositoryProvider));

/// Lazily requests `POST_NOTIFICATIONS` exactly once per app session,
/// immediately before starting playback for the first time — per ADR-005
/// and design.md's Sequence Diagram ("requestNotifPerm... first play
/// only"). `state == null` means "not yet requested this session".
///
/// Kept alive deliberately: an autoDispose provider with no active
/// watchers can be torn down between two song taps (nothing permanently
/// watches this one, it's only read via `.notifier`), which would silently
/// re-prompt on every play and violate "first play only".
@Riverpod(keepAlive: true)
class NotificationPermissionNotifier extends _$NotificationPermissionNotifier {
  @override
  AppPermissionStatus? build() => null;

  Future<void> ensureRequested() async {
    if (state != null) return;
    final gateway = ref.read(permissionGatewayProvider);
    state = await gateway.requestNotificationPermission();
  }
}
