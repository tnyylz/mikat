import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/notification/notification_planner.dart';
import 'package:mikat/core/services/notification/notification_repository.dart';
import 'package:mikat/core/services/notification/notification_settings.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.0082,
  longitude: 28.9784,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

void main() {
  group('NotificationSettings & NotificationRepository', () {
    test('defaults have sunrise off, other 5 prayers on, Friday 60 min before',
        () {
      final defaults = NotificationSettings();

      expect(defaults.ruleFor(PrayerName.sunrise).enabled, isFalse);
      expect(defaults.ruleFor(PrayerName.fajr).enabled, isTrue);
      expect(defaults.ruleFor(PrayerName.dhuhr).enabled, isTrue);
      expect(defaults.ruleFor(PrayerName.asr).enabled, isTrue);
      expect(defaults.ruleFor(PrayerName.maghrib).enabled, isTrue);
      expect(defaults.ruleFor(PrayerName.isha).enabled, isTrue);
      expect(defaults.fridayReminder.enabled, isTrue);
      expect(defaults.fridayReminder.minutesBeforeDhuhr, 60);
    });

    test('persists and restores rules and Friday reminder', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = NotificationRepository(PreferencesStorage(prefs));

      final custom = NotificationSettings()
          .withRule(
            PrayerName.sunrise,
            const PrayerNotificationRule(
              enabled: true,
              offset: NotificationTimingOffset.fifteenMinutesBefore,
            ),
          )
          .withFridayReminder(
            const FridayReminderSettings(
              enabled: false,
              minutesBeforeDhuhr: 90,
            ),
          );

      await repo.saveSettings(custom);
      final loaded = repo.loadSettings();

      expect(loaded.ruleFor(PrayerName.sunrise).enabled, isTrue);
      expect(
        loaded.ruleFor(PrayerName.sunrise).offset,
        NotificationTimingOffset.fifteenMinutesBefore,
      );
      expect(loaded.fridayReminder.enabled, isFalse);
      expect(loaded.fridayReminder.minutesBeforeDhuhr, 90);
    });
  });

  group('buildSevenDayNotificationPlan', () {
    const calculator = PrayerTimeCalculator();

    test('schedules 7 days ahead, skips sunrise & past prayers, adds Friday Kahf',
        () {
      // Wednesday 2026-04-15 09:00 UTC == 12:00 Istanbul (Fajr & Sunrise already passed).
      final now = DateTime.utc(2026, 4, 15, 9, 0, 0);
      final plan = buildSevenDayNotificationPlan(
        calculator: calculator,
        location: _istanbul,
        calculationSettings: const PrayerCalculationSettings(),
        notificationSettings: NotificationSettings(),
        nowInstant: now,
      );

      // Day 0 (Wed): Dhuhr, Asr, Maghrib, Isha (4)
      // Days 1..6 (Thu..Tue): 6 days * 5 prayers = 30
      // Friday (Day 2): +1 Friday Kahf reminder
      // Total = 35 items.
      expect(plan, hasLength(35));
      expect(
        plan.where((i) => i.prayer == PrayerName.sunrise),
        isEmpty,
      );
      expect(
        plan.every((i) => i.scheduledAt.isAfter(now)),
        isTrue,
      );

      final fridayItems = plan
          .where((i) => i.payloadType == NotificationPayloadType.fridayKahf)
          .toList();
      expect(fridayItems, hasLength(1));
      expect(fridayItems.first.scheduledAt.weekday, DateTime.friday);
      expect(fridayItems.first.payload, ScheduledNotificationItem.fridayKahfPayload);
    });

    test('applies 15 and 30 minute lead-time offsets accurately', () {
      final now = DateTime.utc(2026, 4, 15, 0, 0, 0);
      final baseTimes = calculator.calculateForDate(
        latitude: _istanbul.latitude,
        longitude: _istanbul.longitude,
        timeZoneId: _istanbul.timeZoneId,
        countryCode: _istanbul.countryCode,
        year: 2026,
        month: 4,
        day: 15,
      );

      final settings = NotificationSettings()
          .withRule(
            PrayerName.fajr,
            const PrayerNotificationRule(
              enabled: true,
              offset: NotificationTimingOffset.fifteenMinutesBefore,
            ),
          )
          .withRule(
            PrayerName.dhuhr,
            const PrayerNotificationRule(
              enabled: true,
              offset: NotificationTimingOffset.thirtyMinutesBefore,
            ),
          );

      final plan = buildSevenDayNotificationPlan(
        calculator: calculator,
        location: _istanbul,
        calculationSettings: const PrayerCalculationSettings(),
        notificationSettings: settings,
        nowInstant: now,
        daysAhead: 1,
      );

      final fajrItem = plan.firstWhere((i) => i.prayer == PrayerName.fajr);
      final dhuhrItem = plan.firstWhere((i) => i.prayer == PrayerName.dhuhr);

      expect(
        baseTimes.fajr.difference(fajrItem.scheduledAt),
        const Duration(minutes: 15),
      );
      expect(
        baseTimes.dhuhr.difference(dhuhrItem.scheduledAt),
        const Duration(minutes: 30),
      );
    });
  });
}
