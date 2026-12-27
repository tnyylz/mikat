import 'package:material_ui/material_ui.dart';

/// Supported application locales.
const List<Locale> supportedAppLocales = <Locale>[
  Locale('tr'),
  Locale('en'),
];

/// Resolves the active app locale.
///
/// If [preferredLocale] is explicitly set to Turkish (`tr`) or English (`en`),
/// that language is returned. Otherwise, if the device's primary language is
/// Turkish, Turkish is returned; for all other cases (including unsupported
/// languages or empty locale lists), English is used as the default.
Locale resolveAppLocale(
  List<Locale>? deviceLocales, {
  Locale? preferredLocale,
}) {
  if (preferredLocale != null) {
    final preferredCode = preferredLocale.languageCode;
    if (preferredCode == 'tr' || preferredCode == 'en') {
      return Locale(preferredCode);
    }
  }

  if (deviceLocales != null && deviceLocales.isNotEmpty) {
    if (deviceLocales.first.languageCode == 'tr') {
      return const Locale('tr');
    }
  }

  return const Locale('en');
}
