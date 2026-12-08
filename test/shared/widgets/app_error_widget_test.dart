import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_music_player/shared/widgets/app_error_widget.dart';

void main() {
  Future<void> pump(WidgetTester tester, AppErrorWidget widget) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: widget)));

  testWidgets('renders the generic heading and the given message', (
    tester,
  ) async {
    await pump(
      tester,
      const AppErrorWidget(message: 'Could not scan the library.'),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Could not scan the library.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('does not render a Retry button when onRetry is null', (
    tester,
  ) async {
    await pump(tester, const AppErrorWidget(message: 'Oops.'));

    expect(find.text('Retry'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets(
    'renders a Retry button and invokes onRetry exactly once when tapped',
    (tester) async {
      var retryCount = 0;
      await pump(
        tester,
        AppErrorWidget(message: 'Oops.', onRetry: () => retryCount++),
      );

      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(retryCount, 1);
    },
  );
}
