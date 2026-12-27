import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

void main() {
  group('SettingsRepository', () {
    test('returns system defaults when nothing is stored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(PreferencesStorage(prefs));

      final loaded = repository.loadPreferences();

      expect(loaded, const AppPreferences());
      expect(loaded.themePreference, AppThemePreference.system);
      expect(loaded.languagePreference, AppLanguagePreference.system);
    });

    test('persists and restores theme and language preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(PreferencesStorage(prefs));

      await repository.saveThemePreference(AppThemePreference.dark);
      await repository.saveLanguagePreference(AppLanguagePreference.tr);

      final loaded = repository.loadPreferences();
      expect(loaded.themePreference, AppThemePreference.dark);
      expect(loaded.languagePreference, AppLanguagePreference.tr);

      await repository.saveThemePreference(AppThemePreference.light);
      await repository.saveLanguagePreference(AppLanguagePreference.en);

      final updated = repository.loadPreferences();
      expect(updated.themePreference, AppThemePreference.light);
      expect(updated.languagePreference, AppLanguagePreference.en);
    });

    test('falls back to system for unknown stored values', () async {
      SharedPreferences.setMockInitialValues({
        SettingsRepository.themeKey: 'unknown_theme',
        SettingsRepository.languageKey: 'de',
      });
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(PreferencesStorage(prefs));

      final loaded = repository.loadPreferences();
      expect(loaded.themePreference, AppThemePreference.system);
      expect(loaded.languagePreference, AppLanguagePreference.system);
      expect(loaded.hijriOffsetDays, 0);
    });

    test('persists and clamps hijriOffsetDays to [-2, +2]', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(PreferencesStorage(prefs));

      await repository.saveHijriOffsetDays(2);
      expect(repository.loadPreferences().hijriOffsetDays, 2);

      await repository.saveHijriOffsetDays(10);
      expect(repository.loadPreferences().hijriOffsetDays, 2);

      await repository.saveHijriOffsetDays(-5);
      expect(repository.loadPreferences().hijriOffsetDays, -2);
    });
  });
}
