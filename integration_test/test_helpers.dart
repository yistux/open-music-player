import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Polls (pumping real time, not just until animations settle) until
/// [finder] matches something or [timeout] elapses. `pumpAndSettle` alone
/// is not reliable after navigation that triggers a fresh async load (e.g.
/// MediaStore re-query) with no timers/animations for it to detect.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 200));
  }
  final visibleTexts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data)
      .toList();
  // ignore: avoid_print
  print('DEBUG pumpUntilFound timeout. Visible Text widgets: $visibleTexts');
  expect(finder, findsOneWidget, reason: 'Timed out waiting for $finder');
}

/// Like [pumpUntilFound], but succeeds as soon as ANY of [finders] matches.
/// Used where the next screen depends on a race outside the app's control
/// (here: whether the background permission-grant script has already won
/// by the time the app boots).
Future<void> pumpUntilAnyFound(
  WidgetTester tester,
  List<Finder> finders, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    for (final finder in finders) {
      if (finder.evaluate().isNotEmpty) return;
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
  final visibleTexts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data)
      .toList();
  // ignore: avoid_print
  print('DEBUG pumpUntilAnyFound timeout. Visible Text widgets: $visibleTexts');
  fail('Timed out waiting for any of: $finders');
}
