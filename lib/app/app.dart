import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/services/notification/notification_planner.dart';
import 'package:mikat/core/services/notification/notification_service.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/locale_resolution.dart';

/// Root widget for the Mîkat application.
class MikatApp extends ConsumerStatefulWidget {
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
  ConsumerState<MikatApp> createState() => _MikatAppState();
}

class _MikatAppState extends ConsumerState<MikatApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(localNotificationServiceProvider).initialize(
        onNotificationTap: (payload) {
          if (payload == ScheduledNotificationItem.fridayKahfPayload) {
            ref.read(appRouterProvider).go(AppRoutes.quranSurah(18));
          }
        },
      );
      ref
          .read(notificationControllerProvider.notifier)
          .rescheduleFromCurrentState();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(locationControllerProvider, (previous, next) {
      if (previous?.activeLocation != next.activeLocation) {
        ref
            .read(notificationControllerProvider.notifier)
            .rescheduleFromCurrentState();
      }
    });
    ref.listen(prayerSettingsControllerProvider, (previous, next) {
      if (previous != next) {
        ref
            .read(notificationControllerProvider.notifier)
            .rescheduleFromCurrentState();
      }
    });

    final preferences = ref.watch(settingsControllerProvider);
    final router = ref.watch(appRouterProvider);
    final effectiveThemeMode =
        widget.themeMode ?? preferences.themePreference.toThemeMode;
    final effectiveLocale =
        widget.locale ?? preferences.languagePreference.toLocale;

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
