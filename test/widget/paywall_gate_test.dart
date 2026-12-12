import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/features/paywall/entitlement_controller.dart';
import 'package:milelog/features/paywall/paywall_screen.dart';
import 'package:milelog/domain/reports/report_models.dart' as rm;
import 'package:milelog/features/reports/report_controller.dart';
import 'package:milelog/features/reports/report_screen.dart';
import 'package:milelog/platform/entitlement_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

TripReport _report() => TripReportBuilder.build(
      year: 2026,
      generatedAt: DateTime.utc(2026, 12, 13),
      trips: [
        ReportTrip(
          startedAt: DateTime.utc(2026, 3, 4, 9),
          endedAt: DateTime.utc(2026, 3, 4, 10),
          distanceMiles: 20,
          isBusiness: true,
          ratePerMile: 0.725,
          deductionUsd: 14.50,
          startAddress: 'Home',
          endAddress: 'Client',
          purposeNote: 'Client visit',
        ),
      ],
    );

class _FakeExporter implements ReportExporter {
  int pdfCalls = 0;
  int csvCalls = 0;

  @override
  Future<bool> exportPdf(rm.TripReport report) async {
    pdfCalls++;
    return true;
  }

  @override
  Future<bool> exportCsv(rm.TripReport report) async {
    csvCalls++;
    return true;
  }
}

Future<_FakeExporter> _pump(WidgetTester tester, {bool pro = false}) async {
  final exporter = _FakeExporter();
  SharedPreferences.setMockInitialValues(
    pro
        ? {
            PrefsEntitlementStore.planKey: 'pro',
            PrefsEntitlementStore.sourceKey: 'store',
          }
        : {},
  );
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      reportProvider(2026).overrideWith((ref) async => _report()),
      reportExporterProvider.overrideWithValue(exporter),
    ],
    child: MaterialApp(theme: buildAppTheme(), home: const ReportScreen()),
  ));
  await tester.pumpAndSettle();
  return exporter;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a free user tapping PDF lands on the paywall', (tester) async {
    final exporter = await _pump(tester);
    expect(find.text('PDF'), findsOneWidget);

    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();

    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.textContaining('Stop paying'), findsOneWidget);
    expect(exporter.pdfCalls, 0, reason: 'nothing is exported without Pro');
  });

  testWidgets('pro entitlement lets the export path run', (tester) async {
    final exporter = await _pump(tester, pro: true);

    await tester.tap(find.text('PDF'));
    // The address backfill is time-boxed at 2 s before the export starts.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(PaywallScreen), findsNothing);
    expect(exporter.pdfCalls, 1, reason: 'Pro users reach the exporter');
  });

  testWidgets('the home meter reflects the entitlement', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(entitlementProvider).plan.name, 'free');
    await container.read(entitlementProvider.notifier).debugActivate();
    expect(container.read(entitlementProvider).plan.name, 'pro');
    await container.read(entitlementProvider.notifier).debugReset();
    expect(container.read(entitlementProvider).plan.name, 'free');
  });
}
