import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:mikat/features/settings/domain/app_preferences.dart';

enum RamadanTargetEvent {
  suhoorEnd,
  iftar,
}

class RamadanCountdownInfo {
  const RamadanCountdownInfo({
    required this.event,
    required this.targetTime,
    required this.remaining,
  });

  final RamadanTargetEvent event;
  final tz.TZDateTime targetTime;
  final Duration remaining;
}

/// Returns `true` when [localDate] (adjusted by [hijriOffsetDays]) falls in
/// Hijri month 9 (Ramadan).
bool isHijriRamadan(DateTime localDate, {int hijriOffsetDays = 0}) {
  final adjusted = DateTime(
    localDate.year,
    localDate.month,
    localDate.day,
  ).add(Duration(days: hijriOffsetDays));
  try {
    return HijriCalendar.fromDate(adjusted).hMonth == 9;
  } on Object {
    return false;
  }
}

/// Evaluates whether Ramadan mode is active based on [preference] and the
/// Hijri calendar.
bool isRamadanModeActive({
  required RamadanModePreference preference,
  required DateTime localDate,
  int hijriOffsetDays = 0,
}) {
  switch (preference) {
    case RamadanModePreference.on:
      return true;
    case RamadanModePreference.off:
      return false;
    case RamadanModePreference.auto:
      return isHijriRamadan(localDate, hijriOffsetDays: hijriOffsetDays);
  }
}

/// Resolves whether the next Ramadan target is Suhoor end (Fajr) or Iftar
/// (Maghrib) and the remaining duration.
RamadanCountdownInfo resolveRamadanCountdown({
  required tz.TZDateTime now,
  required DailyPrayerTimes today,
  required DailyPrayerTimes tomorrow,
}) {
  if (now.isBefore(today.fajr)) {
    return RamadanCountdownInfo(
      event: RamadanTargetEvent.suhoorEnd,
      targetTime: today.fajr,
      remaining: today.fajr.difference(now),
    );
  }
  if (now.isBefore(today.maghrib)) {
    return RamadanCountdownInfo(
      event: RamadanTargetEvent.iftar,
      targetTime: today.maghrib,
      remaining: today.maghrib.difference(now),
    );
  }
  return RamadanCountdownInfo(
    event: RamadanTargetEvent.suhoorEnd,
    targetTime: tomorrow.fajr,
    remaining: tomorrow.fajr.difference(now),
  );
}
