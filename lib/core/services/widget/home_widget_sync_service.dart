import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/l10n/app_localizations.dart';

import 'home_widget_payload_builder.dart';

/// Abstraction for syncing prayer schedules to the native home screen widget.
abstract interface class HomeWidgetSyncService {
  Future<void> sync({
    required UserLocation? location,
    required PrayerCalculationSettings calculationSettings,
    required AppLocalizations l10n,
    required DateTime nowInstant,
  });
}

/// Android implementation backed by `home_widget`.
class FlutterHomeWidgetSyncService implements HomeWidgetSyncService {
  const FlutterHomeWidgetSyncService({
    PrayerTimeCalculator? calculator,
  }) : _calculator = calculator ?? const PrayerTimeCalculator();

  static const String payloadKey = 'mikat_widget_payload';
  static const String androidProviderName = 'MikatPrayerWidgetProvider';

  final PrayerTimeCalculator _calculator;

  @override
  Future<void> sync({
    required UserLocation? location,
    required PrayerCalculationSettings calculationSettings,
    required AppLocalizations l10n,
    required DateTime nowInstant,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    final jsonPayload = HomeWidgetPayloadBuilder.buildJson(
      calculator: _calculator,
      location: location,
      calculationSettings: calculationSettings,
      l10n: l10n,
      nowInstant: nowInstant,
    );

    try {
      await HomeWidget.saveWidgetData<String>(payloadKey, jsonPayload);
      await HomeWidget.updateWidget(androidName: androidProviderName);
    } on Object {
      // No-op in headless widget tests without platform channels.
    }
  }
}

final homeWidgetSyncServiceProvider = Provider<HomeWidgetSyncService>(
  (ref) => const FlutterHomeWidgetSyncService(),
);
