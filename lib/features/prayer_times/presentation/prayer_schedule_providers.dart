import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';
import 'package:mikat/features/prayer_times/domain/daily_prayer_times.dart';
import 'package:mikat/features/prayer_times/domain/kerahat_calculator.dart';
import 'package:mikat/features/prayer_times/domain/next_prayer_info.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/domain/prayer_name.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Injectable clock returning the current UTC/local instant (overridden in tests).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final prayerTimeCalculatorProvider = Provider<PrayerTimeCalculator>(
  (ref) => const PrayerTimeCalculator(),
);

/// Calculated prayer schedule snapshot rendered by the Home screen.
class HomePrayerSnapshot {
  const HomePrayerSnapshot({
    required this.location,
    required this.nowInCity,
    required this.todayTimes,
    required this.nextPrayer,
    required this.effectiveMethod,
    required this.kerahatIntervals,
  });

  final UserLocation location;
  final tz.TZDateTime nowInCity;
  final DailyPrayerTimes todayTimes;
  final NextPrayerInfo nextPrayer;
  final PrayerCalculationMethod effectiveMethod;
  final List<KerahatInterval> kerahatIntervals;
}

/// Computes the complete schedule snapshot for [location] at [instant].
HomePrayerSnapshot buildHomePrayerSnapshot({
  required PrayerTimeCalculator calculator,
  required UserLocation location,
  required PrayerCalculationSettings settings,
  required DateTime instant,
}) {
  final tzLocation = TimezoneInitializer.resolveLocation(location.timeZoneId);
  final nowInCity = tz.TZDateTime.from(instant.toUtc(), tzLocation);

  final todayTimes = calculator.calculateForDate(
    latitude: location.latitude,
    longitude: location.longitude,
    timeZoneId: location.timeZoneId,
    countryCode: location.countryCode,
    year: nowInCity.year,
    month: nowInCity.month,
    day: nowInCity.day,
    settings: settings,
  );

  final nextPrayer = calculator.calculateNextPrayer(
    latitude: location.latitude,
    longitude: location.longitude,
    timeZoneId: location.timeZoneId,
    countryCode: location.countryCode,
    instant: instant,
    settings: settings,
  );

  final kerahatIntervals = computeKerahatIntervals(todayTimes);

  return HomePrayerSnapshot(
    location: location,
    nowInCity: nowInCity,
    todayTimes: todayTimes,
    nextPrayer: nextPrayer,
    effectiveMethod: settings.effectiveMethod(
      countryCode: location.countryCode,
    ),
    kerahatIntervals: kerahatIntervals,
  );
}

String localizedPrayerName(PrayerName prayer, AppLocalizations l10n) {
  switch (prayer) {
    case PrayerName.fajr:
      return l10n.prayerFajr;
    case PrayerName.sunrise:
      return l10n.prayerSunrise;
    case PrayerName.dhuhr:
      return l10n.prayerDhuhr;
    case PrayerName.asr:
      return l10n.prayerAsr;
    case PrayerName.maghrib:
      return l10n.prayerMaghrib;
    case PrayerName.isha:
      return l10n.prayerIsha;
  }
}

String localizedMethodName(
  PrayerCalculationMethod method,
  AppLocalizations l10n,
) {
  switch (method) {
    case PrayerCalculationMethod.turkiye:
      return l10n.calcMethodTurkiye;
    case PrayerCalculationMethod.muslimWorldLeague:
      return l10n.calcMethodMwl;
    case PrayerCalculationMethod.northAmerica:
      return l10n.calcMethodNorthAmerica;
    case PrayerCalculationMethod.ummAlQura:
      return l10n.calcMethodUmmAlQura;
    case PrayerCalculationMethod.egyptian:
      return l10n.calcMethodEgyptian;
    case PrayerCalculationMethod.karachi:
      return l10n.calcMethodKarachi;
    case PrayerCalculationMethod.dubai:
      return l10n.calcMethodDubai;
    case PrayerCalculationMethod.kuwait:
      return l10n.calcMethodKuwait;
    case PrayerCalculationMethod.qatar:
      return l10n.calcMethodQatar;
    case PrayerCalculationMethod.singapore:
      return l10n.calcMethodSingapore;
  }
}
