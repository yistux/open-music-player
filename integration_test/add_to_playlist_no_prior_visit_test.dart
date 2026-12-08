import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:open_music_player/main.dart' as app;

import 'test_helpers.dart';

/// Regression test for the exact cold-start path that exposed the
/// `playlistsProvider` hang (fixed 2026-11-29, see `main.dart`'s
/// `App.build()`): tap "Add to playlist" on a fresh app session WITHOUT
/// ever visiting the Playlists tab first.
///
/// `app_test.dart`'s suite visits Playlists before opening the dialog, so
/// it never exercises this path directly — it only proves the dialog
/// reflects an existing playlist. This test proves the dialog opens at
/// all (bounded wait, not a hang) when `playlistsProvider` has no other
/// watcher in the tree besides `App.build()`'s app-wide one.
///
/// Run via `make integration-test`, same grant-permission tooling as
/// `app_test.dart` — see that file's doc comment for why.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'add-to-playlist dialog opens without hanging on a cold start that '
    'never visited the Playlists tab',
    (tester) async {
      await app.main();
      await tester.pump(const Duration(seconds: 1));

      final grantAccessButton = find.widgetWithText(
        FilledButton,
        'Grant access',
      );
      final songListMarker = find.byIcon(Icons.playlist_add);
      await pumpUntilAnyFound(tester, [grantAccessButton, songListMarker]);

      if (grantAccessButton.evaluate().isNotEmpty) {
        await tester.tap(grantAccessButton);
        await tester.pump(const Duration(seconds: 1));
      }

      await pumpUntilFound(tester, songListMarker);

      // --- Open "Add to playlist" directly, no Playlists tab visit ---
      await tester.tap(songListMarker.first);

      // Bounded wait: this is the exact regression. If `playlistsProvider`'s
      // future hangs with no other watcher in the tree, this times out and
      // fails loudly instead of hanging indefinitely.
      await pumpUntilFound(tester, find.text('Add to playlist'));
      expect(
        find.text('No playlists yet — create one from the Playlists tab.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
