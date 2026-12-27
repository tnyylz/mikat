import 'package:timezone/timezone.dart' as tz;

import 'prayer_name.dart';

/// Calculated daily prayer times localized to the selected city's timezone.
class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.year,
    required this.month,
    required this.day,
    required this.timeZoneId,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final int year;
  final int month;
  final int day;
  final String timeZoneId;

  final tz.TZDateTime fajr;
  final tz.TZDateTime sunrise;
  final tz.TZDateTime dhuhr;
  final tz.TZDateTime asr;
  final tz.TZDateTime maghrib;
  final tz.TZDateTime isha;

  tz.TZDateTime timeFor(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return fajr;
      case PrayerName.sunrise:
        return sunrise;
      case PrayerName.dhuhr:
        return dhuhr;
      case PrayerName.asr:
        return asr;
      case PrayerName.maghrib:
        return maghrib;
      case PrayerName.isha:
        return isha;
    }
  }

  List<({PrayerName prayer, tz.TZDateTime time})> get entries => [
        (prayer: PrayerName.fajr, time: fajr),
        (prayer: PrayerName.sunrise, time: sunrise),
        (prayer: PrayerName.dhuhr, time: dhuhr),
        (prayer: PrayerName.asr, time: asr),
        (prayer: PrayerName.maghrib, time: maghrib),
        (prayer: PrayerName.isha, time: isha),
      ];
}
