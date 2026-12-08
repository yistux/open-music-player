import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:open_music_player/main.dart' as app;

import 'test_helpers.dart';

/// On-device E2E regression suite. Replaces the manual adb+screenshot QA
/// loop used during local-library-playback's post-apply testing.
///
/// Run via `make integration-test`, not `flutter test` directly: that
/// target launches `scripts/grant_test_permissions.sh` in the background
/// (a single adb connection with an ON-DEVICE retry loop granting
/// `READ_MEDIA_AUDIO`) before running `flutter test`, because `flutter
/// test integration_test/*.dart` does a clean reinstall of the APK on
/// every run, wiping any previous grant.
///
/// That background script still races this test's own startup — the app
/// may boot before the grant lands — so this test tolerates either
/// outcome: if the permission-rationale screen ("Grant access") appears,
/// it taps through; otherwise it proceeds directly to the song list.
///
/// Precondition: at least one real song visible to MediaStore on the
/// device/emulator (e.g. "Test Silent Song").

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add-to-playlist dialog reflects a just-created playlist '
      '(regression: playlistsProvider must not hang when read via '
      '.future from a tap handler without an active watcher)', (tester) async {
    await app.main();
    await tester.pump(const Duration(seconds: 1));

    // The background grant script (see make integration-test) races this
    // boot: either the permission is already granted and the song list
    // shows directly, or the rationale screen ("Grant access") shows
    // first. Handle both.
    final grantAccessButton = find.widgetWithText(FilledButton, 'Grant access');
    final songListMarker = find.byIcon(Icons.playlist_add);
    await pumpUntilAnyFound(tester, [grantAccessButton, songListMarker]);

    if (grantAccessButton.evaluate().isNotEmpty) {
      await tester.tap(grantAccessButton);
      await tester.pump(const Duration(seconds: 1));
    }

    // Not `pumpAndSettle`: its `duration` argument is the per-pump step,
    // NOT a timeout (that's a separate, 10-minutes-by-default parameter),
    // so a `CircularProgressIndicator` on screen would hang it for 10
    // minutes instead of failing fast.
    await pumpUntilFound(tester, songListMarker);

    // --- Create a playlist from the Playlists tab ---
    await tester.tap(find.byTooltip('Playlists'));
    await tester.pumpAndSettle();

    final playlistName = 'E2E_${DateTime.now().millisecondsSinceEpoch}';
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), playlistName);
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();
    expect(find.text(playlistName), findsOneWidget);

    // --- Back to Library ---
    await tester.pageBack();
    await tester.pumpAndSettle();
    await pumpUntilFound(tester, songListMarker);

    // --- Open "Add to playlist" for the first song ---
    await tester.tap(songListMarker.first);

    // Bounded wait, NOT an indefinite one: this is the exact regression
    // this test guards against. If `playlistsProvider`'s future hangs
    // (the bug found 2026-11-29), this must time out and fail loudly
    // instead of us having to notice a frozen screenshot — which is
    // exactly why this uses `pumpUntilFound`, not `pumpAndSettle`:
    // `pumpAndSettle`'s real timeout defaults to 10 minutes.
    await pumpUntilFound(tester, find.text('Add to playlist'));
    expect(find.text(playlistName), findsOneWidget);
    expect(
      find.text('No playlists yet — create one from the Playlists tab.'),
      findsNothing,
    );

    // Clean up: dismiss the dialog.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  }, timeout: const Timeout(Duration(minutes: 2)));
}
