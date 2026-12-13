import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';
import 'package:milelog/features/tracking/tracking_engine.dart';
import 'package:milelog/features/tracking/tracking_status_card.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('enabled but idle reads as watching, and offers Stop',
      (tester) async {
    var stopped = false;
    await tester.pumpWidget(_wrap(TrackingStatusView(
      snapshot: const TrackingSnapshot(
        state: TrackingState.idle,
        liveMiles: 0,
        enabled: true,
      ),
      onStop: () => stopped = true,
      onEnable: () {},
    )));

    // The ongoing notification already says "watching for drives"; the card
    // must not contradict it.
    expect(find.text('Watching for drives'), findsOneWidget);
    expect(find.text('Auto-tracking off'), findsNothing);
    expect(find.text('Enable'), findsNothing);

    await tester.tap(find.text('Stop'));
    expect(stopped, isTrue);
  });

  testWidgets('off state offers Enable, not Stop', (tester) async {
    await tester.pumpWidget(_wrap(TrackingStatusView(
      snapshot: TrackingSnapshot.idle,
      onEnable: () {},
    )));

    expect(find.text('Auto-tracking off'), findsOneWidget);
    expect(find.text('Enable'), findsOneWidget);
    expect(find.text('Stop'), findsNothing);
  });

  testWidgets('recording shows live miles and Stop', (tester) async {
    await tester.pumpWidget(_wrap(TrackingStatusView(
      snapshot: const TrackingSnapshot(
        state: TrackingState.tracking,
        liveMiles: 7.2,
        enabled: true,
      ),
      onStop: () {},
    )));

    expect(find.text('Recording · 7.2 mi'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
  });
}
