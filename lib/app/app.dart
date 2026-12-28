import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/ads/ad_consent_service.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/notification/notification_controller.dart';
import 'package:mikat/core/services/notification/notification_planner.dart';
import 'package:mikat/core/services/notification/notification_service.dart';
import 'package:mikat/core/services/widget/home_widget_sync_service.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/app_localizations_en.dart';
import 'package:mikat/l10n/app_localizations_tr.dart';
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
      ref.read(notificationControllerProvider.notifier).syncLockScreenVerse();
      ref.read(adConsentControllerProvider.notifier).initialize();
      _syncHomeWidget();
    });
  }

  void _syncHomeWidget() {
    final location = ref.read(locationControllerProvider).activeLocation;
    final calcSettings = ref.read(prayerSettingsControllerProvider);
    final lang = ref.read(settingsControllerProvider).languagePreference;
    final l10n = lang == AppLanguagePreference.en
        ? AppLocalizationsEn()
        : AppLocalizationsTr();
    ref.read(homeWidgetSyncServiceProvider).sync(
          location: location,
          calculationSettings: calcSettings,
          l10n: l10n,
          nowInstant: ref.read(clockProvider)(),
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(locationControllerProvider, (previous, next) {
      if (previous?.activeLocation != next.activeLocation) {
        ref
            .read(notificationControllerProvider.notifier)
            .rescheduleFromCurrentState();
        _syncHomeWidget();
      }
    });
    ref.listen(prayerSettingsControllerProvider, (previous, next) {
      if (previous != next) {
        ref
            .read(notificationControllerProvider.notifier)
            .rescheduleFromCurrentState();
        _syncHomeWidget();
      }
    });
    ref.listen(settingsControllerProvider, (previous, next) {
      if (previous?.languagePreference != next.languagePreference) {
        _syncHomeWidget();
        ref.read(notificationControllerProvider.notifier).syncLockScreenVerse();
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
