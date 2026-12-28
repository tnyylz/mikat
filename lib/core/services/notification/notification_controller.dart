import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/widget/daily_verse_lock_screen_service.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_settings_controller.dart';
import 'package:mikat/features/quran/data/daily_ayah_repository.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';
import 'package:mikat/features/settings/presentation/settings_controller.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/app_localizations_en.dart';
import 'package:mikat/l10n/app_localizations_tr.dart';

import 'notification_planner.dart';
import 'notification_repository.dart';
import 'notification_service.dart';
import 'notification_settings.dart';

/// Manages notification preferences, permission status, and 7-day rescheduling.
class NotificationController extends Notifier<NotificationSettings> {
  @override
  NotificationSettings build() {
    return ref.watch(notificationRepositoryProvider).loadSettings();
  }

  Future<void> setPrayerEnabled(PrayerName prayer, bool enabled) async {
    final currentRule = state.ruleFor(prayer);
    final updated = state.withRule(
      prayer,
      currentRule.copyWith(enabled: enabled),
    );
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await rescheduleFromCurrentState();
  }

  Future<void> setPrayerOffset(
    PrayerName prayer,
    NotificationTimingOffset offset,
  ) async {
    final currentRule = state.ruleFor(prayer);
    final updated = state.withRule(
      prayer,
      currentRule.copyWith(offset: offset),
    );
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await rescheduleFromCurrentState();
  }

  Future<void> setFridayReminderEnabled(bool enabled) async {
    final updated = state.withFridayReminder(
      state.fridayReminder.copyWith(enabled: enabled),
    );
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await rescheduleFromCurrentState();
  }

  Future<void> setFridayReminderMinutes(int minutes) async {
    final updated = state.withFridayReminder(
      state.fridayReminder.copyWith(minutesBeforeDhuhr: minutes),
    );
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await rescheduleFromCurrentState();
  }

  Future<void> setRamadanRemindersEnabled(bool enabled) async {
    final updated = state.withRamadanRemindersEnabled(enabled);
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await rescheduleFromCurrentState();
  }

  Future<void> setLockScreenVerseEnabled(bool enabled) async {
    final updated = state.withLockScreenVerseEnabled(enabled);
    state = updated;
    await ref.read(notificationRepositoryProvider).saveSettings(updated);
    await syncLockScreenVerse();
  }

  Future<void> syncLockScreenVerse() async {
    final l10n = _resolveActiveLocalizations();
    final localeCode = l10n is AppLocalizationsEn ? 'en' : 'tr';
    final ayahs = await ref.read(dailyAyahRepositoryProvider).loadAll();
    final now = ref.read(clockProvider)();
    final todayAyah = selectDailyAyah(ayahs, now);

    final lockService = ref.read(dailyVerseLockScreenServiceProvider);
    await lockService.syncWidget(
      ayah: todayAyah,
      l10n: l10n,
      localeCode: localeCode,
    );
    await lockService.setLockScreenNotificationEnabled(
      enabled: state.lockScreenVerseEnabled,
      ayah: todayAyah,
      l10n: l10n,
      localeCode: localeCode,
    );
  }

  Future<NotificationPermissionState> requestPermissionsAndRefresh() async {
    final status =
        await ref.read(localNotificationServiceProvider).requestPermissions();
    ref.invalidate(notificationPermissionsProvider);
    await rescheduleFromCurrentState();
    return status;
  }

  Future<void> rescheduleFromCurrentState() async {
    final location = ref.read(locationControllerProvider).activeLocation;
    final service = ref.read(localNotificationServiceProvider);
    if (location == null) {
      await service.cancelAll();
      return;
    }

    final permissions = await service.checkPermissions();
    if (!permissions.notificationsGranted) {
      return;
    }

    final calcSettings = ref.read(prayerSettingsControllerProvider);
    final appPrefs = ref.read(settingsControllerProvider);
    final calculator = ref.read(prayerTimeCalculatorProvider);
    final now = ref.read(clockProvider)();
    final items = buildSevenDayNotificationPlan(
      calculator: calculator,
      location: location,
      calculationSettings: calcSettings,
      notificationSettings: state,
      nowInstant: now,
      ramadanMode: appPrefs.ramadanModePreference,
      hijriOffsetDays: appPrefs.hijriOffsetDays,
    );

    final l10n = _resolveActiveLocalizations();
    await service.replaceScheduledNotifications(
      items: items,
      useExactAlarms: permissions.exactAlarmsGranted,
      messageBuilder: (item) {
        if (item.payloadType == NotificationPayloadType.fridayKahf) {
          return (
            title: l10n.notifFridayTitle,
            body: l10n.notifFridayBody,
          );
        }
        if (item.payloadType == NotificationPayloadType.ramadanSuhoor) {
          return (
            title: l10n.notifRamadanSuhoorTitle,
            body: l10n.notifRamadanSuhoorBody(location.cityName),
          );
        }
        if (item.payloadType == NotificationPayloadType.ramadanIftar) {
          return (
            title: l10n.notifRamadanIftarTitle,
            body: l10n.notifRamadanIftarBody(location.cityName),
          );
        }
        final prayerLabel = localizedPrayerName(item.prayer!, l10n);
        if (item.offsetMinutes == 0) {
          return (
            title: l10n.notifPrayerOnTimeTitle(prayerLabel),
            body: l10n.notifPrayerOnTimeBody(location.cityName),
          );
        }
        return (
          title: l10n.notifPrayerBeforeTitle(
            prayerLabel,
            item.offsetMinutes.toString(),
          ),
          body: l10n.notifPrayerBeforeBody(location.cityName),
        );
      },
    );
  }

  AppLocalizations _resolveActiveLocalizations() {
    final lang = ref.read(settingsControllerProvider).languagePreference;
    if (lang == AppLanguagePreference.tr) return AppLocalizationsTr();
    if (lang == AppLanguagePreference.en) return AppLocalizationsEn();
    return AppLocalizationsTr();
  }
}

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationSettings>(
  NotificationController.new,
);

final notificationPermissionsProvider =
    FutureProvider<NotificationPermissionState>(
  (ref) => ref.watch(localNotificationServiceProvider).checkPermissions(),
);
