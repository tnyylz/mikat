import 'package:timezone/timezone.dart' as tz;

import 'daily_prayer_times.dart';
import 'kerahat_config.dart';

/// Identifies each of the three daily kerahat windows.
enum KerahatPeriodType {
  afterSunrise,
  beforeDhuhr,
  beforeMaghrib,
}

/// Time interval `[start, end)` representing a kerahat window.
class KerahatInterval {
  const KerahatInterval({
    required this.type,
    required this.start,
    required this.end,
  });

  final KerahatPeriodType type;
  final tz.TZDateTime start;
  final tz.TZDateTime end;

  bool contains(tz.TZDateTime instant) {
    return !instant.isBefore(start) && instant.isBefore(end);
  }
}

/// Computes kerahat intervals for [prayerTimes] using [config].
///
/// Returns an empty list while [config.isEnabled] is `false` (default state
/// until Diyanet durations are verified and populated in [KerahatConfig.current]).
List<KerahatInterval> computeKerahatIntervals(
  DailyPrayerTimes prayerTimes, {
  KerahatConfig config = KerahatConfig.current,
}) {
  if (!config.isEnabled) {
    return const <KerahatInterval>[];
  }

  return <KerahatInterval>[
    KerahatInterval(
      type: KerahatPeriodType.afterSunrise,
      start: prayerTimes.sunrise,
      end: prayerTimes.sunrise.add(
        Duration(minutes: config.afterSunriseMinutes!),
      ),
    ),
    KerahatInterval(
      type: KerahatPeriodType.beforeDhuhr,
      start: prayerTimes.dhuhr.subtract(
        Duration(minutes: config.beforeDhuhrMinutes!),
      ),
      end: prayerTimes.dhuhr,
    ),
    KerahatInterval(
      type: KerahatPeriodType.beforeMaghrib,
      start: prayerTimes.maghrib.subtract(
        Duration(minutes: config.beforeMaghribMinutes!),
      ),
      end: prayerTimes.maghrib,
    ),
  ];
}
