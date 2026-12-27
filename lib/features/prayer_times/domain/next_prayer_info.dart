import 'package:timezone/timezone.dart' as tz;

import 'daily_prayer_times.dart';
import 'prayer_name.dart';

/// Describes the next upcoming prayer and remaining time until it starts.
class NextPrayerInfo {
  const NextPrayerInfo({
    required this.prayer,
    required this.time,
    required this.remaining,
    required this.isTomorrow,
  });

  final PrayerName prayer;
  final tz.TZDateTime time;
  final Duration remaining;
  final bool isTomorrow;
}

/// Resolves the next prayer after [now].
///
/// If all prayers for [today] have passed (or [now] is at/after Isha), returns
/// [tomorrow]'s Fajr with `isTomorrow: true`.
NextPrayerInfo resolveNextPrayer({
  required tz.TZDateTime now,
  required DailyPrayerTimes today,
  required DailyPrayerTimes tomorrow,
}) {
  for (final entry in today.entries) {
    if (entry.time.isAfter(now)) {
      return NextPrayerInfo(
        prayer: entry.prayer,
        time: entry.time,
        remaining: entry.time.difference(now),
        isTomorrow: false,
      );
    }
  }

  return NextPrayerInfo(
    prayer: PrayerName.fajr,
    time: tomorrow.fajr,
    remaining: tomorrow.fajr.difference(now),
    isTomorrow: true,
  );
}

/// Returns the most recent prayer whose time is at or before [now], or `null`
/// if [now] is before today's Fajr.
PrayerName? resolveCurrentPrayerWindow({
  required tz.TZDateTime now,
  required DailyPrayerTimes today,
}) {
  PrayerName? current;
  for (final entry in today.entries) {
    if (!entry.time.isAfter(now)) {
      current = entry.prayer;
    } else {
      break;
    }
  }
  return current;
}
