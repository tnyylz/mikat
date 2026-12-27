import 'package:material_ui/material_ui.dart';

/// User-selected theme mode preference.
enum AppThemePreference {
  system,
  light,
  dark;

  ThemeMode get toThemeMode {
    switch (this) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  static AppThemePreference fromStorage(String? raw) {
    for (final value in AppThemePreference.values) {
      if (value.name == raw) return value;
    }
    return AppThemePreference.system;
  }
}

/// User-selected application language preference.
enum AppLanguagePreference {
  system,
  tr,
  en;

  Locale? get toLocale {
    switch (this) {
      case AppLanguagePreference.system:
        return null;
      case AppLanguagePreference.tr:
        return const Locale('tr');
      case AppLanguagePreference.en:
        return const Locale('en');
    }
  }

  static AppLanguagePreference fromStorage(String? raw) {
    for (final value in AppLanguagePreference.values) {
      if (value.name == raw) return value;
    }
    return AppLanguagePreference.system;
  }
}

/// Persisted user appearance and language preferences.
@immutable
class AppPreferences {
  const AppPreferences({
    this.themePreference = AppThemePreference.system,
    this.languagePreference = AppLanguagePreference.system,
  });

  final AppThemePreference themePreference;
  final AppLanguagePreference languagePreference;

  AppPreferences copyWith({
    AppThemePreference? themePreference,
    AppLanguagePreference? languagePreference,
  }) {
    return AppPreferences(
      themePreference: themePreference ?? this.themePreference,
      languagePreference: languagePreference ?? this.languagePreference,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppPreferences &&
            other.themePreference == themePreference &&
            other.languagePreference == languagePreference);
  }

  @override
  int get hashCode => Object.hash(themePreference, languagePreference);
}
