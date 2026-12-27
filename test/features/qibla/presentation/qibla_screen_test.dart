import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/qibla/data/compass_service.dart';
import 'package:mikat/features/qibla/data/magnetic_declination_service.dart';
import 'package:mikat/features/qibla/presentation/qibla_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

class _FakeCompassService implements CompassService {
  _FakeCompassService(this._stream);

  final Stream<CompassReading> _stream;

  @override
  Stream<CompassReading> get readings => _stream;
}

class _FixedDeclinationService extends MagneticDeclinationService {
  _FixedDeclinationService(this.declination);

  final double declination;

  @override
  double getDeclinationDegrees({
    required double latitude,
    required double longitude,
    DateTime? date,
  }) {
    return declination;
  }
}

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.0082,
  longitude: 28.9784,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

Widget _wrapQiblaApp({
  required PreferencesStorage storage,
  required CompassService compassService,
  double declination = 6.0,
}) {
  return ProviderScope(
    overrides: [
      preferencesStorageProvider.overrideWithValue(storage),
      compassServiceProvider.overrideWithValue(compassService),
      magneticDeclinationServiceProvider.overrideWithValue(
        _FixedDeclinationService(declination),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const QiblaScreen(),
    ),
  );
}

void main() {
  testWidgets('QiblaScreen prompts for location when none is saved', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapQiblaApp(
        storage: PreferencesStorage(prefs),
        compassService: _FakeCompassService(const Stream.empty()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('qibla_select_location_button')),
      findsOneWidget,
    );
  });

  testWidgets(
      'QiblaScreen applies magnetic declination, shows aligned badge, and shows calibration warning',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = StreamController<CompassReading>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      _wrapQiblaApp(
        storage: PreferencesStorage(prefs),
        compassService: _FakeCompassService(controller.stream),
        declination: 6.0,
      ),
    );
    await tester.pump();

    // Bearing for Istanbul is ~151.5°. With declination +6.0°, magnetic
    // heading 145.5° -> true heading 151.5° (aligned!).
    controller.add(
      const CompassReading(
        headingDegrees: 145.5,
        accuracyDegrees: 5.0,
        shouldCalibrate: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qibla_compass_dial')), findsOneWidget);
    expect(find.byKey(const Key('qibla_aligned_badge')), findsOneWidget);
    expect(find.byKey(const Key('qibla_calibration_warning')), findsNothing);
    expect(find.textContaining('+6.0°'), findsOneWidget);

    // Emit low accuracy / calibration needed -> warning appears.
    controller.add(
      const CompassReading(
        headingDegrees: 80.0,
        accuracyDegrees: 35.0,
        shouldCalibrate: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qibla_aligned_badge')), findsNothing);
    expect(find.byKey(const Key('qibla_calibration_warning')), findsOneWidget);
  });

  testWidgets(
      'QiblaScreen falls back to degree-only view when compass sensor is unavailable',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapQiblaApp(
        storage: PreferencesStorage(prefs),
        compassService: _FakeCompassService(
          Stream<CompassReading>.error(StateError('SENSOR_NOT_FOUND')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qibla_no_sensor_card')), findsOneWidget);
    expect(find.byKey(const Key('qibla_bearing_value')), findsOneWidget);
    expect(find.byKey(const Key('qibla_compass_dial')), findsNothing);
  });
}
