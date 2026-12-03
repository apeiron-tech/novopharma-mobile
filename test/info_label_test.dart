import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novopharma/design/design.dart';
import 'package:novopharma/generated/l10n/app_localizations_fr.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  final l10n = AppLocalizationsFr();
  final explanations = [
    l10n.pointsAvailableInfo,
    l10n.pointsAwaitingValidationInfo,
    l10n.totalPointsInfo,
    l10n.pointsAvailableInfoDermo,
    l10n.totalPointsInfoDermo,
  ];

  testWidgets('opens on a tap on the icon, closes on a touch elsewhere', (
    tester,
  ) async {
    final info = explanations.first;
    await _pump(
      tester,
      InfoLabel(
        label: l10n.pluxeePointsAvailable,
        info: info,
        style: const TextStyle(fontSize: 13),
      ),
    );
    expect(find.text(info), findsNothing);

    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text(info), findsOneWidget);

    // It does not go away on its own while it is being read.
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(find.text(info), findsOneWidget);

    // Nor on a second tap on the icon.
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text(info), findsOneWidget);

    await tester.tapAt(const Offset(12, 12));
    await tester.pumpAndSettle();
    expect(find.text(info), findsNothing);
  });

  testWidgets('the touch area takes in the label and its padding', (
    tester,
  ) async {
    final info = explanations.last;
    await _pump(
      tester,
      InfoLabel(
        label: 'Total cumulé',
        info: info,
        style: const TextStyle(fontSize: 12),
        padding: const EdgeInsets.only(top: 8, bottom: 4),
      ),
    );

    await tester.tap(find.text('cumulé'));
    await tester.pumpAndSettle();
    expect(find.text(info), findsOneWidget);

    await tester.tapAt(const Offset(12, 12));
    await tester.pumpAndSettle();
    expect(find.text(info), findsNothing);

    final icon = tester.getRect(find.byIcon(Icons.info_outline_rounded));
    await tester.tapAt(icon.topCenter - const Offset(0, 6));
    await tester.pumpAndSettle();
    expect(find.text(info), findsOneWidget);
  });

  testWidgets('the icon follows the last word when the label wraps', (
    tester,
  ) async {
    await _pump(
      tester,
      // Room for the two words on one line, but not for the icon after them.
      const SizedBox(
        width: 150,
        child: InfoLabel(
          label: 'Total cumulé',
          info: 'x',
          style: TextStyle(fontSize: 12),
        ),
      ),
    );

    final first = tester.getRect(find.textContaining('Total'));
    final last = tester.getRect(find.text('cumulé'));
    final icon = tester.getRect(find.byIcon(Icons.info_outline_rounded));
    expect(first.height, greaterThan(24), reason: 'the label takes two lines');
    expect(last.top, greaterThan(first.top + 10));
    expect(icon.center.dy, inInclusiveRange(last.top, last.bottom));
    expect(icon.left, greaterThan(last.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('each explanation fits a small phone, large text included', (
    tester,
  ) async {
    // The narrowest Android phones still in use are 320 dp wide.
    const screen = Size(320, 568);
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final textScale in [1.0, 1.3, 2.0]) {
      for (final alignment in [Alignment.centerLeft, Alignment.centerRight]) {
        for (final info in explanations) {
          await _pump(
            tester,
            textScale: textScale,
            Align(
              alignment: alignment,
              child: InfoLabel(
                label: 'Total cumulé',
                info: info,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          );
          await tester.tap(find.byIcon(Icons.info_outline_rounded));
          await tester.pumpAndSettle();

          final bubble = tester.getRect(find.text(info));
          final reason = '"$info" at x$textScale, $alignment: $bubble';
          expect(bubble.left, greaterThanOrEqualTo(8), reason: reason);
          expect(
            bubble.right,
            lessThanOrEqualTo(screen.width - 8),
            reason: reason,
          );
          expect(bubble.top, greaterThanOrEqualTo(0), reason: reason);
          expect(
            bubble.bottom,
            lessThanOrEqualTo(screen.height),
            reason: reason,
          );
          expect(tester.takeException(), isNull, reason: reason);

          await tester.tapAt(const Offset(160, 12));
          await tester.pumpAndSettle();
        }
      }
    }
  });
}
