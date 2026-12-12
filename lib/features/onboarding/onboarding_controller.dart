import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/onboarding/savings_estimate.dart';

const _steps = 4;

class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.profile,
    this.weeklyMiles,
  });

  final int step;
  final DriverProfile? profile;
  final int? weeklyMiles;

  bool get canContinue => switch (step) {
        1 => profile != null,
        2 => weeklyMiles != null,
        _ => true,
      };

  OnboardingState copyWith({
    int? step,
    DriverProfile? profile,
    int? weeklyMiles,
  }) =>
      OnboardingState(
        step: step ?? this.step,
        profile: profile ?? this.profile,
        weeklyMiles: weeklyMiles ?? this.weeklyMiles,
      );
}

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void next() {
    final next = (state.step + 1).clamp(0, _steps - 1);
    state = state.copyWith(step: next);
  }

  void back() => state = state.copyWith(step: (state.step - 1).clamp(0, _steps - 1));

  void selectProfile(DriverProfile profile) => state = OnboardingState(
        step: state.step,
        profile: profile,
        weeklyMiles: state.weeklyMiles ?? profile.defaultWeeklyMiles,
      );

  void setWeeklyMiles(int miles) => state = OnboardingState(
        step: state.step,
        profile: state.profile,
        weeklyMiles: miles.clamp(0, 5000),
      );
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(OnboardingController.new);
