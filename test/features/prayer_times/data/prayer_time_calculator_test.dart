import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/next_prayer_info.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';

typedef _CityFixture = ({
  String name,
  double latitude,
  double longitude,
  String timeZoneId,
  String countryCode,
  int expectedAprilOffsetHours,
});

const List<_CityFixture> _referenceCities = [
  (
    name: 'Istanbul',
    latitude: 41.0082,
    longitude: 28.9784,
    timeZoneId: 'Europe/Istanbul',
    countryCode: 'TR',
    expectedAprilOffsetHours: 3,
  ),
  (
    name: 'Bursa',
    latitude: 40.1885,
    longitude: 29.0610,
    timeZoneId: 'Europe/Istanbul',
    countryCode: 'TR',
    expectedAprilOffsetHours: 3,
  ),
  (
    name: 'Makkah',
    latitude: 21.4225,
    longitude: 39.8262,
    timeZoneId: 'Asia/Riyadh',
    countryCode: 'SA',
    expectedAprilOffsetHours: 3,
  ),
  (
    name: 'London',
    latitude: 51.5074,
    longitude: -0.1278,
    timeZoneId: 'Europe/London',
    countryCode: 'GB',
    expectedAprilOffsetHours: 1,
  ),
  (
    name: 'Oslo',
    latitude: 59.9139,
    longitude: 10.7522,
    timeZoneId: 'Europe/Oslo',
    countryCode: 'NO',
    expectedAprilOffsetHours: 2,
  ),
];

void main() {
  const calculator = PrayerTimeCalculator();

  group('PrayerTimeCalculator reference cities', () {
    for (final city in _referenceCities) {
      test('calculates ordered local prayer times for ${city.name}', () {
        final times = calculator.calculateForDate(
          latitude: city.latitude,
          longitude: city.longitude,
          timeZoneId: city.timeZoneId,
          countryCode: city.countryCode,
          year: 2026,
          month: 4,
          day: 15,
        );

        expect(times.timeZoneId, city.timeZoneId);
        expect(times.fajr.timeZoneOffset.inHours, city.expectedAprilOffsetHours);
        expect(times.dhuhr.timeZoneOffset.inHours, city.expectedAprilOffsetHours);
        expect(times.isha.timeZoneOffset.inHours, city.expectedAprilOffsetHours);

        expect(times.fajr.isBefore(times.sunrise), isTrue);
        expect(times.sunrise.isBefore(times.dhuhr), isTrue);
        expect(times.dhuhr.isBefore(times.asr), isTrue);
        expect(times.asr.isBefore(times.maghrib), isTrue);
        expect(times.maghrib.isBefore(times.isha), isTrue);

        // Plausible local clock bounds in April across all 5 reference cities.
        expect(times.fajr.hour, inInclusiveRange(2, 6));
        expect(times.dhuhr.hour, inInclusiveRange(11, 14));
        expect(times.maghrib.hour, inInclusiveRange(18, 21));
      });
    }
  });

  group('PrayerTimeCalculator timezone and DST handling', () {
    test('adjusts offsets properly across winter and summer DST', () {
      final londonWinter = calculator.calculateForDate(
        latitude: 51.5074,
        longitude: -0.1278,
        timeZoneId: 'Europe/London',
        countryCode: 'GB',
        year: 2026,
        month: 1,
        day: 15,
      );
      final londonSummer = calculator.calculateForDate(
        latitude: 51.5074,
        longitude: -0.1278,
        timeZoneId: 'Europe/London',
        countryCode: 'GB',
        year: 2026,
        month: 7,
        day: 15,
      );
      expect(londonWinter.dhuhr.timeZoneOffset.inHours, 0);
      expect(londonSummer.dhuhr.timeZoneOffset.inHours, 1);

      final osloWinter = calculator.calculateForDate(
        latitude: 59.9139,
        longitude: 10.7522,
        timeZoneId: 'Europe/Oslo',
        countryCode: 'NO',
        year: 2026,
        month: 1,
        day: 15,
      );
      final osloSummer = calculator.calculateForDate(
        latitude: 59.9139,
        longitude: 10.7522,
        timeZoneId: 'Europe/Oslo',
        countryCode: 'NO',
        year: 2026,
        month: 7,
        day: 15,
      );
      expect(osloWinter.dhuhr.timeZoneOffset.inHours, 1);
      expect(osloSummer.dhuhr.timeZoneOffset.inHours, 2);

      // Turkey stays permanently at UTC+3 year-round.
      final istanbulWinter = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 1,
        day: 15,
      );
      final istanbulSummer = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 7,
        day: 15,
      );
      expect(istanbulWinter.dhuhr.timeZoneOffset.inHours, 3);
      expect(istanbulSummer.dhuhr.timeZoneOffset.inHours, 3);
    });

    test('falls back safely to UTC for an unknown timezone identifier', () {
      final times = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Invalid/Timezone',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
      );

      expect(times.timeZoneId, 'Etc/UTC');
      expect(times.dhuhr.timeZoneOffset, Duration.zero);
    });
  });

  group('PrayerTimeCalculator high-latitude, madhab, and adjustments', () {
    test('handles Oslo summer solstice with high-latitude rule cleanly', () {
      final osloSolstice = calculator.calculateForDate(
        latitude: 59.9139,
        longitude: 10.7522,
        timeZoneId: 'Europe/Oslo',
        countryCode: 'NO',
        year: 2026,
        month: 6,
        day: 21,
        settings: const PrayerCalculationSettings(
          highLatitudeStrategy: HighLatitudeStrategy.recommended,
        ),
      );

      expect(osloSolstice.fajr.isBefore(osloSolstice.sunrise), isTrue);
      expect(osloSolstice.sunrise.isBefore(osloSolstice.dhuhr), isTrue);
      expect(osloSolstice.dhuhr.isBefore(osloSolstice.asr), isTrue);
      expect(osloSolstice.asr.isBefore(osloSolstice.maghrib), isTrue);
      expect(osloSolstice.maghrib.isBefore(osloSolstice.isha), isTrue);
    });

    test('Hanafi Asr is later than standard Asr while other prayers match', () {
      final standard = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
        settings: const PrayerCalculationSettings(
          asrJurisprudence: AsrJurisprudence.standard,
        ),
      );
      final hanafi = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
        settings: const PrayerCalculationSettings(
          asrJurisprudence: AsrJurisprudence.hanafi,
        ),
      );

      final asrDiffMinutes = hanafi.asr.difference(standard.asr).inMinutes;
      expect(asrDiffMinutes, inInclusiveRange(35, 90));
      expect(hanafi.fajr, standard.fajr);
      expect(hanafi.sunrise, standard.sunrise);
      expect(hanafi.dhuhr, standard.dhuhr);
      expect(hanafi.maghrib, standard.maghrib);
      expect(hanafi.isha, standard.isha);
    });

    test('applies manual minute adjustments exactly once', () {
      final base = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
      );
      final adjusted = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
        settings: const PrayerCalculationSettings(
          adjustments: PrayerManualAdjustments(
            dhuhr: 15,
            maghrib: -30,
          ),
        ),
      );

      expect(adjusted.dhuhr.difference(base.dhuhr), const Duration(minutes: 15));
      expect(
        adjusted.maghrib.difference(base.maghrib),
        const Duration(minutes: -30),
      );
      expect(adjusted.fajr, base.fajr);
      expect(adjusted.sunrise, base.sunrise);
      expect(adjusted.asr, base.asr);
      expect(adjusted.isha, base.isha);
    });
  });

  group('Next prayer resolution and rollover', () {
    test('returns Dhuhr with exact remaining duration before Dhuhr', () {
      final istanbul = TimezoneInitializer.resolveLocation('Europe/Istanbul');
      final today = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 15,
      );
      final now = today.dhuhr.subtract(const Duration(minutes: 25));

      final next = calculator.calculateNextPrayer(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        instant: now,
      );

      expect(next.prayer, PrayerName.dhuhr);
      expect(next.isTomorrow, isFalse);
      expect(next.remaining, const Duration(minutes: 25));
      expect(
        resolveCurrentPrayerWindow(
          now: tz.TZDateTime.from(now.toUtc(), istanbul),
          today: today,
        ),
        PrayerName.sunrise,
      );
    });

    test('rolls over to tomorrow Fajr after Isha', () {
      final istanbul = TimezoneInitializer.resolveLocation('Europe/Istanbul');
      final afterIsha = tz.TZDateTime(istanbul, 2026, 4, 15, 23, 30);
      final tomorrow = calculator.calculateForDate(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        year: 2026,
        month: 4,
        day: 16,
      );

      final next = calculator.calculateNextPrayer(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
        countryCode: 'TR',
        instant: afterIsha,
      );

      expect(next.prayer, PrayerName.fajr);
      expect(next.isTomorrow, isTrue);
      expect(next.time, tomorrow.fajr);
      expect(next.remaining.isNegative, isFalse);
      expect(next.remaining, tomorrow.fajr.difference(afterIsha));
    });
  });
}
