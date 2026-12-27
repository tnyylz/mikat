import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/notification/notification_planner.dart';
import 'package:mikat/core/services/notification/notification_settings.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/ramadan_mode.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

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
  group('Ramadan mode detection', () {
    test('detects Hijri Ramadan automatically and respects manual overrides',
        () {
      // 2026-02-25 falls in Ramadan 1447 (month 9).
      final ramadanDate = DateTime(2026, 2, 25);
      // 2026-04-15 falls in Shawwal 1447 (month 10).
      final nonRamadanDate = DateTime(2026, 4, 15);

      expect(isHijriRamadan(ramadanDate), isTrue);
      expect(isHijriRamadan(nonRamadanDate), isFalse);

      expect(
        isRamadanModeActive(
          preference: RamadanModePreference.auto,
          localDate: ramadanDate,
        ),
        isTrue,
      );
      expect(
        isRamadanModeActive(
          preference: RamadanModePreference.off,
          localDate: ramadanDate,
        ),
        isFalse,
      );
      expect(
        isRamadanModeActive(
          preference: RamadanModePreference.on,
          localDate: nonRamadanDate,
        ),
        isTrue,
      );
    });
  });

  group('resolveRamadanCountdown', () {
    const calculator = PrayerTimeCalculator();

    test('targets Iftar during daytime and Suhoor end after Maghrib', () {
      final istanbulTz = TimezoneInitializer.resolveLocation('Europe/Istanbul');
      final today = calculator.calculateForDate(
        latitude: _istanbul.latitude,
        longitude: _istanbul.longitude,
        timeZoneId: _istanbul.timeZoneId,
        countryCode: _istanbul.countryCode,
        year: 2026,
        month: 2,
        day: 25,
      );
      final tomorrow = calculator.calculateForDate(
        latitude: _istanbul.latitude,
        longitude: _istanbul.longitude,
        timeZoneId: _istanbul.timeZoneId,
        countryCode: _istanbul.countryCode,
        year: 2026,
        month: 2,
        day: 26,
      );

      final midday = tz.TZDateTime(istanbulTz, 2026, 2, 25, 13, 0);
      final dayResult = resolveRamadanCountdown(
        now: midday,
        today: today,
        tomorrow: tomorrow,
      );
      expect(dayResult.event, RamadanTargetEvent.iftar);
      expect(dayResult.targetTime, today.maghrib);

      final night = tz.TZDateTime(istanbulTz, 2026, 2, 25, 22, 0);
      final nightResult = resolveRamadanCountdown(
        now: night,
        today: today,
        tomorrow: tomorrow,
      );
      expect(nightResult.event, RamadanTargetEvent.suhoorEnd);
      expect(nightResult.targetTime, tomorrow.fajr);
    });
  });

  group('Ramadan reminders in 7-day notification planner', () {
    const calculator = PrayerTimeCalculator();

    test('schedules Suhoor and Iftar notifications when Ramadan mode is on',
        () {
      final now = DateTime.utc(2026, 4, 15, 0, 0, 0);
      final plan = buildSevenDayNotificationPlan(
        calculator: calculator,
        location: _istanbul,
        calculationSettings: const PrayerCalculationSettings(),
        notificationSettings: NotificationSettings(),
        nowInstant: now,
        daysAhead: 1,
        ramadanMode: RamadanModePreference.on,
      );

      expect(
        plan.where((i) => i.payloadType == NotificationPayloadType.ramadanSuhoor),
        hasLength(1),
      );
      expect(
        plan.where((i) => i.payloadType == NotificationPayloadType.ramadanIftar),
        hasLength(1),
      );
    });
  });
}
