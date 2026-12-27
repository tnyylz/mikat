import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

/// Manages persisted prayer calculation preferences.
class PrayerSettingsController extends Notifier<PrayerCalculationSettings> {
  @override
  PrayerCalculationSettings build() {
    return ref.watch(prayerSettingsRepositoryProvider).loadSettings();
  }

  Future<void> setMethodOverride(PrayerCalculationMethod? method) async {
    final updated = method == null
        ? state.copyWith(clearMethodOverride: true)
        : state.copyWith(methodOverride: method);
    state = updated;
    await ref.read(prayerSettingsRepositoryProvider).saveSettings(updated);
  }

  Future<void> setAsrJurisprudence(AsrJurisprudence jurisprudence) async {
    final updated = state.copyWith(asrJurisprudence: jurisprudence);
    state = updated;
    await ref.read(prayerSettingsRepositoryProvider).saveSettings(updated);
  }

  Future<void> setAdjustment(PrayerName prayer, int minutes) async {
    final updated = state.copyWith(
      adjustments: state.adjustments.withAdjustment(prayer, minutes),
    );
    state = updated;
    await ref.read(prayerSettingsRepositoryProvider).saveSettings(updated);
  }

  Future<void> resetAdjustments() async {
    final updated = state.copyWith(
      adjustments: const PrayerManualAdjustments(),
    );
    state = updated;
    await ref.read(prayerSettingsRepositoryProvider).saveSettings(updated);
  }
}

final prayerSettingsControllerProvider =
    NotifierProvider<PrayerSettingsController, PrayerCalculationSettings>(
  PrayerSettingsController.new,
);
