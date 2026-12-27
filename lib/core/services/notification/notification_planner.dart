import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

import 'notification_settings.dart';

enum NotificationPayloadType {
  prayer,
  fridayKahf,
}

/// Deterministic scheduled notification item ready for platform scheduling.
class ScheduledNotificationItem {
  const ScheduledNotificationItem({
    required this.id,
    required this.scheduledAt,
    required this.payloadType,
    this.prayer,
    this.offsetMinutes = 0,
  });

  static const String fridayKahfPayload = 'friday_kahf';

  final int id;
  final tz.TZDateTime scheduledAt;
  final NotificationPayloadType payloadType;
  final PrayerName? prayer;
  final int offsetMinutes;

  String get payload {
    switch (payloadType) {
      case NotificationPayloadType.fridayKahf:
        return fridayKahfPayload;
      case NotificationPayloadType.prayer:
        return 'prayer:${prayer!.name}';
    }
  }
}

/// Pure Dart 7-day notification schedule generator.
List<ScheduledNotificationItem> buildSevenDayNotificationPlan({
  required PrayerTimeCalculator calculator,
  required UserLocation location,
  required PrayerCalculationSettings calculationSettings,
  required NotificationSettings notificationSettings,
  required DateTime nowInstant,
  int daysAhead = 7,
}) {
  final tzLocation = TimezoneInitializer.resolveLocation(location.timeZoneId);
  final nowInCity = tz.TZDateTime.from(nowInstant.toUtc(), tzLocation);
  final items = <ScheduledNotificationItem>[];

  for (var dayOffset = 0; dayOffset < daysAhead; dayOffset++) {
    final targetDate = DateTime.utc(
      nowInCity.year,
      nowInCity.month,
      nowInCity.day + dayOffset,
    );

    final dailyTimes = calculator.calculateForDate(
      latitude: location.latitude,
      longitude: location.longitude,
      timeZoneId: location.timeZoneId,
      countryCode: location.countryCode,
      year: targetDate.year,
      month: targetDate.month,
      day: targetDate.day,
      settings: calculationSettings,
    );

    for (final prayer in PrayerName.values) {
      final rule = notificationSettings.ruleFor(prayer);
      if (!rule.enabled) continue;

      final fireAt = dailyTimes
          .timeFor(prayer)
          .subtract(Duration(minutes: rule.offset.minutes));
      if (!fireAt.isAfter(nowInCity)) continue;

      items.add(
        ScheduledNotificationItem(
          id: (dayOffset * 10) + prayer.index,
          scheduledAt: fireAt,
          payloadType: NotificationPayloadType.prayer,
          prayer: prayer,
          offsetMinutes: rule.offset.minutes,
        ),
      );
    }

    if (targetDate.weekday == DateTime.friday &&
        notificationSettings.fridayReminder.enabled) {
      final fridayAt = dailyTimes.dhuhr.subtract(
        Duration(
          minutes: notificationSettings.fridayReminder.minutesBeforeDhuhr,
        ),
      );
      if (fridayAt.isAfter(nowInCity)) {
        items.add(
          ScheduledNotificationItem(
            id: (dayOffset * 10) + 9,
            scheduledAt: fridayAt,
            payloadType: NotificationPayloadType.fridayKahf,
            offsetMinutes:
                notificationSettings.fridayReminder.minutesBeforeDhuhr,
          ),
        );
      }
    }
  }

  items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  return items;
}
