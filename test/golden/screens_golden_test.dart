import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/features/onboarding/onboarding_copy.dart';
import 'package:milelog/features/onboarding/onboarding_flow.dart';
import 'package:milelog/features/paywall/paywall_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders the real screens to PNGs under test/golden/goldens/.
///
/// Run with:
///   flutter test test/golden/screens_golden_test.dart --update-goldens
///
/// Real font files are loaded because flutter_test otherwise draws every glyph
/// as a filled box, which makes a screenshot useless for reviewing layout.
const _flutterFonts =
    r'C:\dev\flutter\bin\cache\artifacts\material_fonts';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$_flutterFonts\\$f').readAsBytesSync();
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

Widget _wrap(Widget child, SharedPreferences prefs) => ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(theme: buildAppTheme(), home: child),
    );

void _phoneSize(WidgetTester tester, {double height = 900}) {
  tester.view.physicalSize = Size(420 * 2, height * 2);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('golden: onboarding step 1', (tester) async {
    _phoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingFlow),
      matchesGoldenFile('goldens/01_welcome.png'),
    );
  });

  testWidgets('golden: onboarding step 2', (tester) async {
    _phoneSize(tester, height: 1000);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs));
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delivery'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingFlow),
      matchesGoldenFile('goldens/02_profile.png'),
    );
  });

  testWidgets('golden: onboarding step 3 (estimate)', (tester) async {
    _phoneSize(tester, height: 1000);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs));
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rideshare'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, OnboardingCopy.profileCta));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingFlow),
      matchesGoldenFile('goldens/03_estimate.png'),
    );
  });

  testWidgets('golden: onboarding step 4 (permissions)', (tester) async {
    _phoneSize(tester, height: 1000);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_wrap(const OnboardingFlow(), prefs));
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rideshare'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, OnboardingCopy.profileCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(OnboardingCopy.estimateCta));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingFlow),
      matchesGoldenFile('goldens/04_permissions.png'),
    );
  });

  testWidgets('golden: paywall top', (tester) async {
    _phoneSize(tester, height: 1100);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_wrap(const PaywallScreen(), prefs));
    await tester.pumpAndSettle();
    await expectLater(find.byType(PaywallScreen),
        matchesGoldenFile('goldens/05_paywall.png'));
  });
}
