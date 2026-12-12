import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'core/theme.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/onboarding_flow.dart';

class MileLogApp extends StatelessWidget {
  const MileLogApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MileLog',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const RootGate(),
      );
}

/// Onboarding until it is finished, then the drive list.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(onboardingCompletedProvider);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: done ? const HomeScreen() : const OnboardingFlow(),
    );
  }
}
