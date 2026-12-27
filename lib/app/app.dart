import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/locale_resolution.dart';

/// Root widget for the Mîkat application.
class MikatApp extends ConsumerWidget {
  const MikatApp({
    super.key,
    this.themeMode,
    this.locale,
  });

  /// Optional override used mainly in widget tests.
  final ThemeMode? themeMode;

  /// Optional override used mainly in widget tests.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(settingsControllerProvider);
    final router = ref.watch(appRouterProvider);
    final effectiveThemeMode = themeMode ?? preferences.themePreference.toThemeMode;
    final effectiveLocale = locale ?? preferences.languagePreference.toLocale;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: effectiveThemeMode,
      locale: effectiveLocale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (locales, _) =>
          resolveAppLocale(locales, preferredLocale: effectiveLocale),
      routerConfig: router,
    );
  }
}
