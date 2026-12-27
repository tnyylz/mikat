import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

/// Reads and writes user preferences via [PreferencesStorage].
class SettingsRepository {
  const SettingsRepository(this._storage);

  static const String themeKey = 'settings.theme_mode';
  static const String languageKey = 'settings.language';

  final PreferencesStorage _storage;

  AppPreferences loadPreferences() {
    final themeRaw = _storage.getString(themeKey);
    final languageRaw = _storage.getString(languageKey);

    return AppPreferences(
      themePreference: AppThemePreference.fromStorage(themeRaw),
      languagePreference: AppLanguagePreference.fromStorage(languageRaw),
    );
  }

  Future<void> saveThemePreference(AppThemePreference preference) async {
    await _storage.setString(themeKey, preference.name);
  }

  Future<void> saveLanguagePreference(AppLanguagePreference preference) async {
    await _storage.setString(languageKey, preference.name);
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(preferencesStorageProvider)),
);
