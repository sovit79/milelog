import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/domain/reports/rate_notes.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/domain/tax/irs_rates.dart';
import 'package:milelog/features/reports/report_controller.dart';
import 'package:milelog/features/reports/report_screen.dart';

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

  await load('Roboto', ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf', 'roboto-black.ttf']);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

TripReport _sampleReport() {
  final base = DateTime.utc(2026, 3, 4, 9);
  final trips = [
    for (var i = 0; i < 8; i++)
      ReportTrip(
        startedAt: base.add(Duration(days: i * 19, hours: i)),
        endedAt: base.add(Duration(days: i * 19, hours: i + 1)),
        distanceMiles: 12.5 + i * 4.3,
        isBusiness: true,
        // Rate follows the date, like the app does: 72.5c H1, 76c H2.
        ratePerMile: base.add(Duration(days: i * 19)).month >= 7 ? 0.76 : 0.725,
        deductionUsd: ((12.5 + i * 4.3) *
                (base.add(Duration(days: i * 19)).month >= 7 ? 0.76 : 0.725) *
                100)
            .round() /
            100,
        startAddress: 'Home',
        endAddress: 'Client site ${i + 1}',
        purposeNote: i.isEven ? 'Client visit' : 'Job site walkthrough',
      ),
  ];
  return TripReportBuilder.buildWithCounts(
    year: 2026,
    trips: trips,
    unclassified: const [],
    generatedAt: DateTime.utc(2026, 12, 13, 9),
    rateNotes: rateNotesForYear(IrsRates.defaultCalendar, 2026),
  );
}

Widget _app(TripReport report) => ProviderScope(
      overrides: [
        reportProvider(2026).overrideWith((ref) async => report),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: const ReportScreen()),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('report screen shows totals, rates and both export buttons',
      (tester) async {
    tester.view.physicalSize = const Size(420 * 2, 1000 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final report = _sampleReport();
    await tester.pumpWidget(_app(report));
    await tester.pumpAndSettle();

    expect(find.text('DEDUCTION'), findsOneWidget);
    expect(find.textContaining(r'$'), findsWidgets);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text('CSV'), findsOneWidget);
    expect(find.textContaining('72.5 cents/mi'), findsOneWidget);
    expect(find.text('Tax report'), findsOneWidget);
  });

  testWidgets('golden: report screen', (tester) async {
    tester.view.physicalSize = const Size(420 * 2, 1100 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(_sampleReport()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ReportScreen),
      matchesGoldenFile('goldens/07_report.png'),
    );
  });
}