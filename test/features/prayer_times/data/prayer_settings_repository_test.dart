import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

void main() {
  group('PrayerSettingsRepository', () {
    test('returns default settings when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = PrayerSettingsRepository(PreferencesStorage(prefs));

      expect(repo.loadSettings(), const PrayerCalculationSettings());
    });

    test('persists and restores method, Asr school, and adjustments', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = PrayerSettingsRepository(PreferencesStorage(prefs));

      const settings = PrayerCalculationSettings(
        methodOverride: PrayerCalculationMethod.ummAlQura,
        asrJurisprudence: AsrJurisprudence.hanafi,
        adjustments: PrayerManualAdjustments(dhuhr: 10, maghrib: -5),
      );
      await repo.saveSettings(settings);

      final loaded = repo.loadSettings();
      expect(loaded.methodOverride, PrayerCalculationMethod.ummAlQura);
      expect(loaded.asrJurisprudence, AsrJurisprudence.hanafi);
      expect(loaded.adjustments.forPrayer(PrayerName.dhuhr), 10);
      expect(loaded.adjustments.forPrayer(PrayerName.maghrib), -5);
    });

    test('clamps out-of-range stored minute offsets to [-30, +30]', () async {
      SharedPreferences.setMockInitialValues({
        PrayerSettingsRepository.settingsKey:
            '{"adjustments":{"fajr":-99,"isha":55}}',
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = PrayerSettingsRepository(PreferencesStorage(prefs));

      final loaded = repo.loadSettings();
      expect(loaded.adjustments.forPrayer(PrayerName.fajr), -30);
      expect(loaded.adjustments.forPrayer(PrayerName.isha), 30);
    });
  });
}
