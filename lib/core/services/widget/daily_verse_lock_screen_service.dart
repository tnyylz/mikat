import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Abstraction for syncing today's Daily Verse to the Android lock-screen/home
/// widget (`MikatDailyVerseWidgetProvider`) and optional public lock-screen
/// notification card.
abstract interface class DailyVerseLockScreenService {
  Future<void> syncWidget({
    required DailyAyah? ayah,
    required AppLocalizations l10n,
    required String localeCode,
  });

  Future<void> setLockScreenNotificationEnabled({
    required bool enabled,
    required DailyAyah? ayah,
    required AppLocalizations l10n,
    required String localeCode,
  });
}

class AndroidDailyVerseLockScreenService
    implements DailyVerseLockScreenService {
  AndroidDailyVerseLockScreenService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String payloadKey = 'mikat_daily_verse_payload';
  static const String androidProviderName = 'MikatDailyVerseWidgetProvider';
  static const int lockScreenNotificationId = 9001;
  static const String channelId = 'mikat_lock_screen_verse';
  static const String channelName = 'Lock Screen Daily Verse';
  static const String channelDescription =
      'Quietly displays the Daily Verse on the lock screen';

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> syncWidget({
    required DailyAyah? ayah,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    final payload = buildWidgetPayload(
      ayah: ayah,
      l10n: l10n,
      localeCode: localeCode,
    );

    try {
      await HomeWidget.saveWidgetData<String>(payloadKey, payload);
      await HomeWidget.updateWidget(androidName: androidProviderName);
    } on Object {
      // No-op in headless widget tests without platform channels.
    }
  }

  /// Builds JSON payload consumed by `MikatDailyVerseWidgetProvider.kt`.
  static String buildWidgetPayload({
    required DailyAyah? ayah,
    required AppLocalizations l10n,
    required String localeCode,
  }) {
    if (ayah == null) {
      return jsonEncode(<String, String>{
        'badge': l10n.homeDailyAyahTitle,
        'arabic': '',
        'translation': l10n.quranEmptySubtitle,
        'surah': l10n.appTitle,
      });
    }

    return jsonEncode(<String, String>{
      'badge':
          '${l10n.homeDailyAyahTitle} • ${ayah.surahNumber}:${ayah.ayahNumber}',
      'arabic': ayah.arabicText,
      'translation': ayah.translationForLocale(localeCode),
      'surah': '${ayah.surahNameForLocale(localeCode)} • ${l10n.appTitle}',
    });
  }

  @override
  Future<void> setLockScreenNotificationEnabled({
    required bool enabled,
    required DailyAyah? ayah,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    try {
      if (!enabled || ayah == null) {
        await _plugin.cancel(id: lockScreenNotificationId);
        return;
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        settings: const InitializationSettings(android: androidInit),
      );

      final title =
          '${l10n.homeDailyAyahTitle} • ${ayah.surahNameForLocale(localeCode)} ${ayah.surahNumber}:${ayah.ayahNumber}';
      final body =
          '${ayah.arabicText}\n${ayah.translationForLocale(localeCode)}';

      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.low,
        priority: Priority.low,
        visibility: NotificationVisibility.public,
        ongoing: true,
        onlyAlertOnce: true,
        silent: true,
        styleInformation: BigTextStyleInformation(body),
      );

      await _plugin.show(
        id: lockScreenNotificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
      );
    } on Object {
      // No-op in headless widget tests without platform plugin registration.
    }
  }
}

final dailyVerseLockScreenServiceProvider =
    Provider<DailyVerseLockScreenService>(
  (ref) => AndroidDailyVerseLockScreenService(),
);
