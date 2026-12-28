import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';

/// Persists whether the initial onboarding flow has been completed or skipped.
class OnboardingRepository {
  const OnboardingRepository(this._storage);

  static const String completedKey = 'onboarding.completed';

  final PreferencesStorage _storage;

  bool isCompleted() => _storage.getBool(completedKey) ?? false;

  Future<void> markCompleted() async {
    await _storage.setBool(completedKey, true);
  }

  Future<void> reset() async {
    await _storage.remove(completedKey);
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(preferencesStorageProvider)),
);
