import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/core/permissions/domain/entities/app_permission_status.dart';
import 'package:open_music_player/core/permissions/domain/repositories/permission_gateway.dart';
import 'package:open_music_player/core/permissions/presentation/providers/permission_providers.dart';
import 'package:open_music_player/features/library/domain/entities/library_folder.dart';
import 'package:open_music_player/features/library/domain/entities/song.dart';
import 'package:open_music_player/features/library/presentation/pages/library_page.dart';
import 'package:open_music_player/features/library/presentation/providers/library_providers.dart';
import 'package:open_music_player/features/playlists/presentation/providers/playlists_providers.dart';

/// Task 4.6: widget tests for the Library screen's permission-gated UI
/// states. Follows the exact `ProviderScope` override pattern established
/// in `test/widget_test.dart` to avoid ever touching a real platform
/// channel (`permission_handler`, `on_audio_query`, drift's real file
/// executor) from a widget test.
class _FakePermissionGateway implements PermissionGateway {
  _FakePermissionGateway(this._status);

  final AppPermissionStatus _status;
  int openAppSettingsCallCount = 0;

  @override
  Future<AppPermissionStatus> checkAudioPermissionStatus() async => _status;

  @override
  Future<AppPermissionStatus> requestAudioPermission() async => _status;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async => _status;

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCallCount++;
    return true;
  }

  @override
  Future<AppPermissionStatus> requestManageExternalStoragePermission() async =>
      _status;

  @override
  Future<AppPermissionStatus>
  checkManageExternalStoragePermissionStatus() async => _status;
}

Widget wrapWithMaterialApp(Widget child, {required List<dynamic> overrides}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(home: child),
  );
}

void main() {
  group('permanently denied', () {
    testWidgets('shows the settings view, not the rationale/retry views', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(
        AppPermissionStatus.permanentlyDenied,
      );
      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Permission required'), findsOneWidget);
      expect(find.text('Open settings'), findsOneWidget);
      expect(find.text('Grant access'), findsNothing);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets(
      'tapping "Open settings" routes to app settings, never the OS dialog',
      (tester) async {
        final gateway = _FakePermissionGateway(
          AppPermissionStatus.permanentlyDenied,
        );
        await tester.pumpWidget(
          wrapWithMaterialApp(
            const LibraryPage(),
            overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open settings'));
        await tester.pumpAndSettle();

        expect(gateway.openAppSettingsCallCount, 1);
      },
    );
  });

  group('denied — first launch (needs rationale)', () {
    testWidgets('shows the rationale view, not the generic retry view', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.denied);
      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Access your music'), findsOneWidget);
      expect(find.text('Grant access'), findsOneWidget);
      expect(find.text('Permission denied'), findsNothing);
    });

    testWidgets('tapping "Grant access" invokes the OS-dialog request path', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.denied);
      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Grant access'));
      await tester.pumpAndSettle();

      // Still denied (the fake always returns `denied`), but now it must
      // show the RETRY view, not the rationale view again — because
      // `hasRequestedBefore` flips to true after the first request.
      expect(find.text('Permission denied'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Access your music'), findsNothing);
    });
  });

  group('denied — after a prior request (retry view)', () {
    testWidgets('a second-and-later denial shows retry, not rationale', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.denied);
      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
        ),
      );
      await tester.pumpAndSettle();
      // First grant-access tap marks hasRequestedBefore = true.
      await tester.tap(find.text('Grant access'));
      await tester.pumpAndSettle();

      expect(find.text('Permission denied'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('granted', () {
    testWidgets('renders the folder list, not any permission-gate view', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.granted);
      final song = const Song(
        id: 1,
        title: 'Test Song',
        artist: 'Test Artist',
        album: 'Test Album',
        albumId: 1,
        duration: Duration(minutes: 3),
        uri: 'content://media/external/audio/media/1',
        filePath: '/music/test.mp3',
      );
      final folder = LibraryFolder(
        path: '/music',
        name: 'music',
        songs: [song],
      );

      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [
            permissionGatewayProvider.overrideWithValue(gateway),
            songsProvider.overrideWith((ref) async => [song]),
            foldersProvider.overrideWith((ref) async => [folder]),
            favoritesProvider.overrideWith((ref) => Stream.value(<int>{})),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('music'), findsOneWidget);
      expect(find.text('Permission required'), findsNothing);
      expect(find.text('Access your music'), findsNothing);
    });

    testWidgets('empty library shows the empty-state message, not an error', (
      tester,
    ) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.granted);

      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [
            permissionGatewayProvider.overrideWithValue(gateway),
            songsProvider.overrideWith((ref) async => const []),
            foldersProvider.overrideWith((ref) async => const []),
            favoritesProvider.overrideWith((ref) => Stream.value(<int>{})),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No folders found on this device.'), findsOneWidget);
    });

    testWidgets('the Playlists AppBar icon is enabled', (tester) async {
      final gateway = _FakePermissionGateway(AppPermissionStatus.granted);

      await tester.pumpWidget(
        wrapWithMaterialApp(
          const LibraryPage(),
          overrides: [
            permissionGatewayProvider.overrideWithValue(gateway),
            songsProvider.overrideWith((ref) async => const []),
            foldersProvider.overrideWith((ref) async => const []),
            favoritesProvider.overrideWith((ref) => Stream.value(<int>{})),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<IconButton>(find.byType(IconButton));
      expect(button.onPressed, isNotNull);
    });
  });

  group('regression: Playlists AppBar icon', () {
    // Bugfix: `favoriteSongsProvider` (watched by the Playlists page's
    // Favorites section) awaits `songsProvider.future`, which — per
    // `songsProvider`'s own doc comment — is only ever meant to be watched
    // once permission is already granted. Before this fix, the icon was
    // always enabled, so navigating to Playlists pre-grant left Favorites
    // stuck retrying a `PermissionRequiredException` for ~38s (Riverpod 3's
    // default retry policy) before showing a raw error.
    for (final status in [
      AppPermissionStatus.denied,
      AppPermissionStatus.permanentlyDenied,
    ]) {
      testWidgets('is disabled while permission is $status', (tester) async {
        final gateway = _FakePermissionGateway(status);

        await tester.pumpWidget(
          wrapWithMaterialApp(
            const LibraryPage(),
            overrides: [permissionGatewayProvider.overrideWithValue(gateway)],
          ),
        );
        await tester.pumpAndSettle();

        final button = tester.widget<IconButton>(find.byType(IconButton));
        expect(button.onPressed, isNull);
      });
    }
  });
}
