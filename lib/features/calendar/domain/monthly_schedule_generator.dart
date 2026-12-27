import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';

/// Pure Dart helper generating all daily prayer times for a Gregorian month.
List<DailyPrayerTimes> generateMonthlyPrayerSchedule({
  required PrayerTimeCalculator calculator,
  required UserLocation location,
  required PrayerCalculationSettings settings,
  required int year,
  required int month,
}) {
  final daysInMonth = DateTime.utc(year, month + 1, 0).day;
  return List<DailyPrayerTimes>.generate(
    daysInMonth,
    (index) => calculator.calculateForDate(
      latitude: location.latitude,
      longitude: location.longitude,
      timeZoneId: location.timeZoneId,
      countryCode: location.countryCode,
      year: year,
      month: month,
      day: index + 1,
      settings: settings,
    ),
    growable: false,
  );
}
