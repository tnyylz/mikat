import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/onboarding/data/onboarding_repository.dart';

/// Tracks whether the user has finished or skipped initial onboarding.
class OnboardingController extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(onboardingRepositoryProvider).isCompleted();
  }

  Future<void> completeOnboarding() async {
    state = true;
    await ref.read(onboardingRepositoryProvider).markCompleted();
  }

  Future<void> resetOnboarding() async {
    state = false;
    await ref.read(onboardingRepositoryProvider).reset();
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
