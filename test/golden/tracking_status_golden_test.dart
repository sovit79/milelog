import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';
import 'package:milelog/features/tracking/tracking_engine.dart';
import 'package:milelog/features/tracking/tracking_status_card.dart';

const _fonts = r'C:\dev\flutter\bin\cache\artifacts\material_fonts';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$_fonts\\$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('golden: recorder states', (tester) async {
    tester.view.physicalSize = const Size(420 * 2, 400 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrackingStatusView(
                snapshot: TrackingSnapshot.idle,
                onEnable: () {},
              ),
              const SizedBox(height: 12),
              TrackingStatusView(
                snapshot: const TrackingSnapshot(
                  state: TrackingState.idle,
                  liveMiles: 0,
                  enabled: true,
                ),
                onStop: () {},
              ),
              const SizedBox(height: 12),
              TrackingStatusView(
                snapshot: const TrackingSnapshot(
                  state: TrackingState.armed,
                  liveMiles: 0,
                ),
                onEnable: () {},
              ),
              const SizedBox(height: 12),
              TrackingStatusView(
                snapshot: const TrackingSnapshot(
                  state: TrackingState.tracking,
                  liveMiles: 2.4,
                ),
                onStop: () {},
              ),
            ],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/06_recorder_states.png'),
    );
  });
}
