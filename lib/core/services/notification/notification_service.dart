import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_planner.dart';

typedef NotificationMessage = ({String title, String body});
typedef NotificationMessageBuilder = NotificationMessage Function(
  ScheduledNotificationItem item,
);

/// Current Android notification and exact-alarm permission state.
class NotificationPermissionState {
  const NotificationPermissionState({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;
}

/// Abstraction over platform notification scheduling for clean testability.
abstract interface class LocalNotificationService {
  Future<void> initialize({void Function(String? payload)? onNotificationTap});
  Future<NotificationPermissionState> checkPermissions();
  Future<NotificationPermissionState> requestPermissions();
  Future<void> replaceScheduledNotifications({
    required List<ScheduledNotificationItem> items,
    required NotificationMessageBuilder messageBuilder,
    required bool useExactAlarms,
  });
  Future<void> cancelAll();
}

/// Android/local implementation powered by `flutter_local_notifications`.
class FlutterLocalNotificationsService implements LocalNotificationService {
  FlutterLocalNotificationsService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'mikat_prayer_times';
  static const String channelName = 'Prayer Times';
  static const String channelDescription =
      'Daily prayer time notifications and Friday reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize({
    void Function(String? payload)? onNotificationTap,
  }) async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          onNotificationTap?.call(response.payload);
        },
      );

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        onNotificationTap?.call(launchDetails.notificationResponse?.payload);
      }

      _initialized = true;
    } on Object {
      // No-op in headless widget tests without platform plugin registration.
    }
  }

  @override
  Future<NotificationPermissionState> checkPermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const NotificationPermissionState(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );
    }

    await initialize();
    if (!_initialized) {
      return const NotificationPermissionState(
        notificationsGranted: false,
        exactAlarmsGranted: false,
      );
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final notifEnabled = await android?.areNotificationsEnabled() ?? false;
    final exactEnabled =
        await android?.canScheduleExactNotifications() ?? false;

    return NotificationPermissionState(
      notificationsGranted: notifEnabled,
      exactAlarmsGranted: exactEnabled,
    );
  }

  @override
  Future<NotificationPermissionState> requestPermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const NotificationPermissionState(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );
    }

    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final notifGranted =
        await android?.requestNotificationsPermission() ?? false;
    final exactGranted = await android?.requestExactAlarmsPermission() ?? false;

    return NotificationPermissionState(
      notificationsGranted: notifGranted,
      exactAlarmsGranted: exactGranted,
    );
  }

  @override
  Future<void> replaceScheduledNotifications({
    required List<ScheduledNotificationItem> items,
    required NotificationMessageBuilder messageBuilder,
    required bool useExactAlarms,
  }) async {
    await initialize();
    await _plugin.cancelAll();

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    final preferredMode = useExactAlarms
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (final item in items) {
      final message = messageBuilder(item);
      try {
        await _plugin.zonedSchedule(
          id: item.id,
          title: message.title,
          body: message.body,
          scheduledDate: item.scheduledAt,
          notificationDetails: details,
          androidScheduleMode: preferredMode,
          payload: item.payload,
        );
      } on PlatformException {
        if (preferredMode == AndroidScheduleMode.exactAllowWhileIdle) {
          await _plugin.zonedSchedule(
            id: item.id,
            title: message.title,
            body: message.body,
            scheduledDate: item.scheduledAt,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: item.payload,
          );
        }
      }
    }
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    if (!_initialized) return;
    await _plugin.cancelAll();
  }
}

final localNotificationServiceProvider = Provider<LocalNotificationService>(
  (ref) => FlutterLocalNotificationsService(),
);
