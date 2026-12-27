import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

/// Reads and writes user preferences via [PreferencesStorage].
class SettingsRepository {
  const SettingsRepository(this._storage);

  static const String themeKey = 'settings.theme_mode';
  static const String languageKey = 'settings.language';
  static const String hijriOffsetKey = 'settings.hijri_offset_days';

  final PreferencesStorage _storage;

  AppPreferences loadPreferences() {
    final themeRaw = _storage.getString(themeKey);
    final languageRaw = _storage.getString(languageKey);
    final hijriRaw = int.tryParse(_storage.getString(hijriOffsetKey) ?? '');

    return AppPreferences(
      themePreference: AppThemePreference.fromStorage(themeRaw),
      languagePreference: AppLanguagePreference.fromStorage(languageRaw),
      hijriOffsetDays: (hijriRaw ?? 0).clamp(
        AppPreferences.minHijriOffsetDays,
        AppPreferences.maxHijriOffsetDays,
      ),
    );
  }

  Future<void> saveThemePreference(AppThemePreference preference) async {
    await _storage.setString(themeKey, preference.name);
  }

  Future<void> saveLanguagePreference(AppLanguagePreference preference) async {
    await _storage.setString(languageKey, preference.name);
  }

  Future<void> saveHijriOffsetDays(int offsetDays) async {
    final clamped = offsetDays.clamp(
      AppPreferences.minHijriOffsetDays,
      AppPreferences.maxHijriOffsetDays,
    );
    await _storage.setString(hijriOffsetKey, clamped.toString());
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(preferencesStorageProvider)),
);
