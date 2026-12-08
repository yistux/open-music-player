import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/player/data/datasources/audio_focus_handler.dart';
import 'package:open_music_player/features/player/presentation/providers/player_providers.dart';
import 'package:open_music_player/features/playlists/domain/entities/playlist.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';
import 'package:open_music_player/main.dart';

/// No-op fake — the real `PermissionHandlerGateway` hits a platform
/// channel with no native responder in a widget test, which leaves the
/// Library screen's permission check stuck on `AsyncValue.loading()`
/// forever (a `CircularProgressIndicator` keeps `pumpAndSettle` from ever
/// settling). This smoke test only cares that `App` renders, not the
/// actual permission flow — see task 4.6 for real permission-state widget
/// tests with proper status variations.
class _FakePermissionGateway implements PermissionGateway {
  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestAudioPermission() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      AppPermissionStatus.denied;

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<AppPermissionStatus> requestManageExternalStoragePermission() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus>
  checkManageExternalStoragePermissionStatus() async =>
      AppPermissionStatus.denied;
}

/// Skips the real `audio_session` platform-channel call `App` triggers
/// eagerly on every build — same reasoning as [_FakePermissionGateway].
class _FakeAudioFocusHandler extends AudioFocusHandler {
  _FakeAudioFocusHandler() : super(() async {});

  @override
  Future<void> init() async {}
}

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          permissionGatewayProvider.overrideWithValue(_FakePermissionGateway()),
          audioFocusHandlerProvider.overrideWith(
            (ref) => _FakeAudioFocusHandler(),
          ),
          // `App` eagerly `ref.watch`es `playlistsProvider` (see main.dart's
          // doc comment — fixes a real "Add to playlist" hang bug), which
          // without this override would construct the real drift
          // `AppDatabase`/background isolate here, same reasoning as the
          // two fakes above.
          playlistsProvider.overrideWith((ref) => Stream.value(<Playlist>[])),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(App), findsOneWidget);
  });
}
