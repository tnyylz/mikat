import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:timezone/timezone.dart' as tz;

import '../domain/daily_prayer_times.dart';
import '../domain/next_prayer_info.dart';
import '../domain/prayer_calculation_settings.dart';
import '../domain/prayer_name.dart';
import 'timezone_initializer.dart';

/// Pure Dart prayer time calculator powered by `adhan_dart` and `timezone`.
class PrayerTimeCalculator {
  const PrayerTimeCalculator();

  /// Calculates daily prayer times for a Gregorian date in the target city's
  /// IANA timezone ([timeZoneId]).
  DailyPrayerTimes calculateForDate({
    required double latitude,
    required double longitude,
    required String timeZoneId,
    required int year,
    required int month,
    required int day,
    PrayerCalculationSettings settings = const PrayerCalculationSettings(),
    String? countryCode,
  }) {
    final location = TimezoneInitializer.resolveLocation(timeZoneId);
    final coordinates = adhan.Coordinates(latitude, longitude);
    final method = settings.effectiveMethod(countryCode: countryCode);
    final parameters = _buildParameters(method, coordinates, settings);

    final calculated = adhan.PrayerTimes(
      date: DateTime.utc(year, month, day),
      coordinates: coordinates,
      calculationParameters: parameters,
    );

    tz.TZDateTime toCityTime(DateTime utcDateTime) {
      return tz.TZDateTime.from(utcDateTime.toUtc(), location);
    }

    return DailyPrayerTimes(
      year: year,
      month: month,
      day: day,
      timeZoneId: location.name,
      fajr: toCityTime(calculated.fajr),
      sunrise: toCityTime(calculated.sunrise),
      dhuhr: toCityTime(calculated.dhuhr),
      asr: toCityTime(calculated.asr),
      maghrib: toCityTime(calculated.maghrib),
      isha: toCityTime(calculated.isha),
    );
  }

  /// Calculates the next upcoming prayer relative to [instant] in the target
  /// city's IANA timezone ([timeZoneId]).
  NextPrayerInfo calculateNextPrayer({
    required double latitude,
    required double longitude,
    required String timeZoneId,
    required DateTime instant,
    PrayerCalculationSettings settings = const PrayerCalculationSettings(),
    String? countryCode,
  }) {
    final location = TimezoneInitializer.resolveLocation(timeZoneId);
    final nowInCity = tz.TZDateTime.from(instant.toUtc(), location);

    final today = calculateForDate(
      latitude: latitude,
      longitude: longitude,
      timeZoneId: location.name,
      year: nowInCity.year,
      month: nowInCity.month,
      day: nowInCity.day,
      settings: settings,
      countryCode: countryCode,
    );

    final tomorrowDate = DateTime.utc(
      nowInCity.year,
      nowInCity.month,
      nowInCity.day + 1,
    );
    final tomorrow = calculateForDate(
      latitude: latitude,
      longitude: longitude,
      timeZoneId: location.name,
      year: tomorrowDate.year,
      month: tomorrowDate.month,
      day: tomorrowDate.day,
      settings: settings,
      countryCode: countryCode,
    );

    return resolveNextPrayer(now: nowInCity, today: today, tomorrow: tomorrow);
  }

  adhan.CalculationParameters _buildParameters(
    PrayerCalculationMethod method,
    adhan.Coordinates coordinates,
    PrayerCalculationSettings settings,
  ) {
    final params = _methodParameters(method);
    params.madhab = settings.asrJurisprudence == AsrJurisprudence.hanafi
        ? adhan.Madhab.hanafi
        : adhan.Madhab.shafi;
    params.highLatitudeRule = _highLatitudeRule(
      settings.highLatitudeStrategy,
      coordinates,
    );
    params.adjustments = <adhan.Prayer, int>{
      adhan.Prayer.fajr: settings.adjustments.forPrayer(PrayerName.fajr),
      adhan.Prayer.sunrise: settings.adjustments.forPrayer(PrayerName.sunrise),
      adhan.Prayer.dhuhr: settings.adjustments.forPrayer(PrayerName.dhuhr),
      adhan.Prayer.asr: settings.adjustments.forPrayer(PrayerName.asr),
      adhan.Prayer.maghrib: settings.adjustments.forPrayer(PrayerName.maghrib),
      adhan.Prayer.isha: settings.adjustments.forPrayer(PrayerName.isha),
    };
    return params;
  }

  adhan.CalculationParameters _methodParameters(PrayerCalculationMethod method) {
    switch (method) {
      case PrayerCalculationMethod.turkiye:
        return adhan.CalculationMethodParameters.turkiye();
      case PrayerCalculationMethod.muslimWorldLeague:
        return adhan.CalculationMethodParameters.muslimWorldLeague();
      case PrayerCalculationMethod.northAmerica:
        return adhan.CalculationMethodParameters.northAmerica();
      case PrayerCalculationMethod.ummAlQura:
        return adhan.CalculationMethodParameters.ummAlQura();
      case PrayerCalculationMethod.egyptian:
        return adhan.CalculationMethodParameters.egyptian();
      case PrayerCalculationMethod.karachi:
        return adhan.CalculationMethodParameters.karachi();
      case PrayerCalculationMethod.dubai:
        return adhan.CalculationMethodParameters.dubai();
      case PrayerCalculationMethod.kuwait:
        return adhan.CalculationMethodParameters.kuwait();
      case PrayerCalculationMethod.qatar:
        return adhan.CalculationMethodParameters.qatar();
      case PrayerCalculationMethod.singapore:
        return adhan.CalculationMethodParameters.singapore();
    }
  }

  adhan.HighLatitudeRule _highLatitudeRule(
    HighLatitudeStrategy strategy,
    adhan.Coordinates coordinates,
  ) {
    switch (strategy) {
      case HighLatitudeStrategy.recommended:
        return adhan.HighLatitudeRule.recommended(coordinates);
      case HighLatitudeStrategy.middleOfTheNight:
        return adhan.HighLatitudeRule.middleOfTheNight;
      case HighLatitudeStrategy.seventhOfTheNight:
        return adhan.HighLatitudeRule.seventhOfTheNight;
      case HighLatitudeStrategy.twilightAngle:
        return adhan.HighLatitudeRule.twilightAngle;
    }
  }
}
