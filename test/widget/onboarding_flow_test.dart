import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/domain/permissions/permission_plan.dart';
import 'package:milelog/features/onboarding/onboarding_copy.dart';
import 'package:milelog/features/onboarding/onboarding_flow.dart';
import 'package:milelog/features/paywall/free_tier.dart';
import 'package:milelog/features/paywall/paywall_copy.dart';
import 'package:milelog/features/paywall/paywall_screen.dart';
import 'package:milelog/platform/permission_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

Future<SharedPreferences> _prefs([Map<String, Object> seed = const {}]) async {
  SharedPreferences.setMockInitialValues(seed);
  return SharedPreferences.getInstance();
}

Widget _wrap(Widget child, SharedPreferences prefs, {PermissionGateway? gateway}) =>
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (gateway != null) permissionGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: child),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboarding walks 4 steps and persists completion', (tester) async {
    final prefs = await _prefs();
    final gateway = FakePermissionGateway();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs, gateway: gateway));

    // Step 1
    expect(find.textContaining('Every business mile'), findsOneWidget);
    expect(find.text(OnboardingCopy.welcomeCta), findsOneWidget);

    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();

    // Step 2 — cannot continue without picking a profile.
    expect(find.text(OnboardingCopy.profileTitle), findsOneWidget);
    final cta = find.widgetWithText(FilledButton, OnboardingCopy.profileCta);
    expect(tester.widget<FilledButton>(cta).onPressed, isNull);

    await tester.tap(find.text('Rideshare'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(cta).onPressed, isNotNull);

    await tester.tap(cta);
    await tester.pumpAndSettle();

    // Step 3 — the estimate shows a real number computed from the 2026 rates.
    expect(find.textContaining('ESTIMATED 2026 DEDUCTION'), findsOneWidget);
    expect(find.textContaining('Blended 2026 IRS rate'), findsOneWidget);
    // 500 mi/week default for rideshare x 48 weeks at ~74.3c => $17.8k-ish.
    expect(find.textContaining(r'$17,'), findsWidgets);

    await tester.tap(find.text(OnboardingCopy.estimateCta));
    await tester.pumpAndSettle();

    // Step 4 — permissions. Nothing is granted yet, so the card offers the
    // request button; granting it flips the card to "Allowed".
    expect(find.textContaining('Three settings'), findsOneWidget);
    expect(find.text(OnboardingCopy.permissionLocationTitle), findsOneWidget);
    expect(find.text('Allow location'), findsOneWidget);

    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();
    expect(gateway.requested, contains(PermissionKind.foregroundLocation));
    expect(find.text('Allow location'), findsNothing);

    await tester.tap(find.text(OnboardingCopy.permissionCta));
    await tester.pumpAndSettle();

    expect(prefs.getString(onboardingCompletedKey), isNotNull);
    expect(prefs.getString(onboardingProfileKey), 'rideshare');
    expect(prefs.getInt(onboardingWeeklyMilesKey), 500);
  });

  testWidgets('back button reverses a step', (tester) async {
    final prefs = await _prefs();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs));
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    expect(find.text(OnboardingCopy.profileTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Every business mile'), findsOneWidget);
  });

  testWidgets('paywall shows both plans, comparison and legal links',
      (tester) async {
    // Tall viewport so the whole paywall is laid out in one frame.
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await _prefs();
    await tester.pumpWidget(_wrap(const PaywallScreen(), prefs));

    expect(find.textContaining('Stop paying'), findsOneWidget);
    expect(find.text(r'$29.99 / year'), findsOneWidget);
    expect(find.text(r'$4.99 / month'), findsOneWidget);
    expect(find.text(PaywallCopy.cta), findsOneWidget);
    expect(find.text('Restore purchase'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.textContaining('renews automatically'), findsOneWidget);

    // Tapping the monthly card moves the selection; the CTA reflects the plan.
    await tester.tap(find.text(r'$4.99 / month'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('free tier meter renders the limit', (tester) async {
    final prefs = await _prefs();
    await tester.pumpWidget(_wrap(
      Scaffold(
        body: Builder(
          builder: (context) => Text(
            '${FreeTier.freeTripsPerMonth} free, '
            '${FreeTier.percentCheaper}% cheaper',
          ),
        ),
      ),
      prefs,
    ));
    expect(find.text('40 free, 79% cheaper'), findsOneWidget);
  });
}
