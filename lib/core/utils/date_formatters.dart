import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import 'package:mikat/l10n/app_localizations.dart';

/// Shared time, countdown, Gregorian date, and Hijri date formatters.
abstract final class AppDateFormatters {
  /// Formats a [DateTime] using 24-hour `HH:mm` notation in its own zone.
  static String formatTime24(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Formats a [DateTime] per locale rule: 24-hour in Turkish, 12-hour AM/PM
  /// in English (`PROJE.md` Section 4).
  static String formatTime(
    DateTime dateTime, {
    required String localeCode,
  }) {
    if (localeCode == 'tr') {
      return formatTime24(dateTime);
    }
    final rawHour = dateTime.hour;
    final period = rawHour >= 12 ? 'PM' : 'AM';
    final hour12 = rawHour % 12 == 0 ? 12 : rawHour % 12;
    final hour = hour12.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  /// Formats a remaining [Duration] compactly (e.g. `1 sa 24 dk` / `01h 24m`).
  static String formatCompactDuration(
    Duration duration, {
    required String localeCode,
  }) {
    final clamped = duration.isNegative ? Duration.zero : duration;
    final hours = clamped.inHours;
    final minutes = clamped.inMinutes % 60;
    if (localeCode == 'tr') {
      if (hours > 0) return '$hours sa ${minutes.toString().padLeft(2, '0')} dk';
      return '$minutes dk';
    }
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes}m';
  }

  /// Formats a remaining [Duration] as `HH:MM:SS`, clamping negative values
  /// to `00:00:00`.
  static String formatCountdown(Duration duration) {
    final totalSeconds = duration.isNegative ? 0 : duration.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Formats a local calendar date using localized Gregorian month names.
  static String formatGregorianDate(
    DateTime localDate, {
    required String localeCode,
  }) {
    final calendarDate = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    );
    return DateFormat.yMMMMd(localeCode).format(calendarDate);
  }

  /// Formats a local calendar date in the Hijri calendar with an optional
  /// day adjustment ([hijriOffsetDays], typically `-2..+2`).
  static String formatHijriDate(
    DateTime localDate, {
    required AppLocalizations l10n,
    int hijriOffsetDays = 0,
  }) {
    final adjusted = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    ).add(Duration(days: hijriOffsetDays));

    try {
      final hijri = HijriCalendar.fromDate(adjusted);
      final monthName = _hijriMonthName(hijri.hMonth, l10n);
      return '${hijri.hDay} $monthName ${hijri.hYear}';
    } on Object {
      return '';
    }
  }

  static String _hijriMonthName(int month, AppLocalizations l10n) {
    switch (month) {
      case 1:
        return l10n.hijriMonth1;
      case 2:
        return l10n.hijriMonth2;
      case 3:
        return l10n.hijriMonth3;
      case 4:
        return l10n.hijriMonth4;
      case 5:
        return l10n.hijriMonth5;
      case 6:
        return l10n.hijriMonth6;
      case 7:
        return l10n.hijriMonth7;
      case 8:
        return l10n.hijriMonth8;
      case 9:
        return l10n.hijriMonth9;
      case 10:
        return l10n.hijriMonth10;
      case 11:
        return l10n.hijriMonth11;
      case 12:
        return l10n.hijriMonth12;
      default:
        return '';
    }
  }
}
