import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:mikat/features/prayer_times/domain/kerahat_calculator.dart';
import 'package:mikat/features/prayer_times/domain/kerahat_config.dart';

void main() {
  late tz.Location istanbul;
  late DailyPrayerTimes sampleTimes;

  setUpAll(() {
    istanbul = TimezoneInitializer.resolveLocation('Europe/Istanbul');
    sampleTimes = DailyPrayerTimes(
      year: 2026,
      month: 4,
      day: 15,
      timeZoneId: 'Europe/Istanbul',
      fajr: tz.TZDateTime(istanbul, 2026, 4, 15, 4, 45),
      sunrise: tz.TZDateTime(istanbul, 2026, 4, 15, 6, 20),
      dhuhr: tz.TZDateTime(istanbul, 2026, 4, 15, 13, 10),
      asr: tz.TZDateTime(istanbul, 2026, 4, 15, 16, 50),
      maghrib: tz.TZDateTime(istanbul, 2026, 4, 15, 19, 45),
      isha: tz.TZDateTime(istanbul, 2026, 4, 15, 21, 15),
    );
  });

  group('KerahatConfig.current (default disabled state)', () {
    test('keeps all durations null and isEnabled false until verified', () {
      expect(KerahatConfig.current.afterSunriseMinutes, isNull);
      expect(KerahatConfig.current.beforeDhuhrMinutes, isNull);
      expect(KerahatConfig.current.beforeMaghribMinutes, isNull);
      expect(KerahatConfig.current.isEnabled, isFalse);
    });

    test('computeKerahatIntervals returns empty list with default config', () {
      expect(computeKerahatIntervals(sampleTimes), isEmpty);
    });

    test('remains disabled if any single duration is null or non-positive', () {
      const partialConfig = KerahatConfig(
        afterSunriseMinutes: 45,
        beforeDhuhrMinutes: null,
        beforeMaghribMinutes: 45,
      );
      const zeroConfig = KerahatConfig(
        afterSunriseMinutes: 0,
        beforeDhuhrMinutes: 30,
        beforeMaghribMinutes: 45,
      );

      expect(partialConfig.isEnabled, isFalse);
      expect(zeroConfig.isEnabled, isFalse);
      expect(
        computeKerahatIntervals(sampleTimes, config: partialConfig),
        isEmpty,
      );
      expect(
        computeKerahatIntervals(sampleTimes, config: zeroConfig),
        isEmpty,
      );
    });
  });

  group('computeKerahatIntervals (synthetic test config)', () {
    test('computes exact [start, end) windows when all durations are supplied',
        () {
      // Synthetic values strictly for testing calculation logic — NOT religious guidance.
      const syntheticTestConfig = KerahatConfig(
        afterSunriseMinutes: 45,
        beforeDhuhrMinutes: 30,
        beforeMaghribMinutes: 45,
      );

      final intervals = computeKerahatIntervals(
        sampleTimes,
        config: syntheticTestConfig,
      );

      expect(intervals, hasLength(3));

      final afterSunrise = intervals[0];
      expect(afterSunrise.type, KerahatPeriodType.afterSunrise);
      expect(afterSunrise.start, tz.TZDateTime(istanbul, 2026, 4, 15, 6, 20));
      expect(afterSunrise.end, tz.TZDateTime(istanbul, 2026, 4, 15, 7, 5));
      expect(
        afterSunrise.contains(tz.TZDateTime(istanbul, 2026, 4, 15, 6, 20)),
        isTrue,
      );
      expect(
        afterSunrise.contains(tz.TZDateTime(istanbul, 2026, 4, 15, 7, 5)),
        isFalse,
      );

      final beforeDhuhr = intervals[1];
      expect(beforeDhuhr.type, KerahatPeriodType.beforeDhuhr);
      expect(beforeDhuhr.start, tz.TZDateTime(istanbul, 2026, 4, 15, 12, 40));
      expect(beforeDhuhr.end, tz.TZDateTime(istanbul, 2026, 4, 15, 13, 10));
      expect(
        beforeDhuhr.contains(tz.TZDateTime(istanbul, 2026, 4, 15, 12, 55)),
        isTrue,
      );

      final beforeMaghrib = intervals[2];
      expect(beforeMaghrib.type, KerahatPeriodType.beforeMaghrib);
      expect(beforeMaghrib.start, tz.TZDateTime(istanbul, 2026, 4, 15, 19, 0));
      expect(beforeMaghrib.end, tz.TZDateTime(istanbul, 2026, 4, 15, 19, 45));
      expect(
        beforeMaghrib.contains(tz.TZDateTime(istanbul, 2026, 4, 15, 19, 44)),
        isTrue,
      );
      expect(
        beforeMaghrib.contains(tz.TZDateTime(istanbul, 2026, 4, 15, 19, 45)),
        isFalse,
      );
    });
  });
}
