import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/settings/data/settings_repository.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

/// Manages persisted theme and language preferences.
class SettingsController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() {
    return ref.watch(settingsRepositoryProvider).loadPreferences();
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    state = state.copyWith(themePreference: preference);
    await ref.read(settingsRepositoryProvider).saveThemePreference(preference);
  }

  Future<void> setLanguagePreference(AppLanguagePreference preference) async {
    state = state.copyWith(languagePreference: preference);
    await ref.read(settingsRepositoryProvider).saveLanguagePreference(preference);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppPreferences>(
  SettingsController.new,
);
