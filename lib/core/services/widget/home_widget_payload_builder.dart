import 'dart:convert';

import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Pure Dart builder producing the JSON payload consumed by the Android
/// `MikatPrayerWidgetProvider`.
abstract final class HomeWidgetPayloadBuilder {
  static String buildJson({
    required PrayerTimeCalculator calculator,
    required UserLocation? location,
    required PrayerCalculationSettings calculationSettings,
    required AppLocalizations l10n,
    required DateTime nowInstant,
    int daysAhead = 7,
  }) {
    if (location == null) {
      return jsonEncode(<String, dynamic>{
        'city': l10n.appTitle,
        'noLocationText': l10n.homeNoLocationTitle,
        'entries': const <Map<String, dynamic>>[],
      });
    }

    final tzLocation = TimezoneInitializer.resolveLocation(location.timeZoneId);
    final nowInCity = tz.TZDateTime.from(nowInstant.toUtc(), tzLocation);
    final entries = <Map<String, dynamic>>[];

    for (var dayOffset = 0; dayOffset < daysAhead; dayOffset++) {
      final targetDate = DateTime.utc(
        nowInCity.year,
        nowInCity.month,
        nowInCity.day + dayOffset,
      );
      final daily = calculator.calculateForDate(
        latitude: location.latitude,
        longitude: location.longitude,
        timeZoneId: location.timeZoneId,
        countryCode: location.countryCode,
        year: targetDate.year,
        month: targetDate.month,
        day: targetDate.day,
        settings: calculationSettings,
      );

      for (final prayer in PrayerName.values) {
        final time = daily.timeFor(prayer);
        if (!time.isAfter(nowInCity)) continue;

        entries.add(<String, dynamic>{
          'label': localizedPrayerName(prayer, l10n),
          'timeText': AppDateFormatters.formatTime24(time),
          'epochMs': time.millisecondsSinceEpoch,
        });
      }
    }

    return jsonEncode(<String, dynamic>{
      'city': location.cityName,
      'noLocationText': l10n.homeNoLocationTitle,
      'entries': entries,
    });
  }
}
