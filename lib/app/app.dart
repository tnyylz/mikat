import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/locale_resolution.dart';

/// Root widget for the Mîkat application.
class MikatApp extends StatelessWidget {
  const MikatApp({
    super.key,
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  final ThemeMode themeMode;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (locales, _) =>
          resolveAppLocale(locales, preferredLocale: locale),
      home: const _AppShellPlaceholder(),
    );
  }
}

/// Temporary Phase 1 Task 1 placeholder replaced by the 5-tab router in Task 2.
class _AppShellPlaceholder extends StatelessWidget {
  const _AppShellPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeColors = Theme.of(context).extension<AppThemeColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceMd),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: AppTokens.cardBorderRadius,
            side: BorderSide(color: themeColors.accentOrnament),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Center(
              child: Text(
                l10n.navHome,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
