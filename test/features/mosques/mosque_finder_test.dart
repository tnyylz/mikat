import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/mosques/data/mosque_launcher_service.dart';
import 'package:mikat/features/mosques/domain/mosque_search_uri_builder.dart';
import 'package:mikat/features/mosques/presentation/mosque_finder_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

class _FakeMosqueMapLauncher implements MosqueMapLauncher {
  UserLocation? lastLocation;
  String? lastQuery;
  bool shouldSucceed = true;

  @override
  Future<bool> openNearbyMosques({
    required UserLocation? location,
    required String query,
  }) async {
    lastLocation = location;
    lastQuery = query;
    return shouldSucceed;
  }
}

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.01384,
  longitude: 28.94966,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

void main() {
  group('MosqueSearchUriBuilder', () {
    test('builds Android geo URI with coordinates and encoded query', () {
      final uri = MosqueSearchUriBuilder.buildMapUri(
        location: _istanbul,
        query: 'cuma camisi',
        preferGeoUri: true,
      );

      expect(uri.scheme, 'geo');
      expect(uri.toString(), contains('41.013840,28.949660'));
      expect(uri.toString(), contains('cuma+camisi'));
    });

    test('builds OpenStreetMap fallback URI when geo scheme is not preferred',
        () {
      final uri = MosqueSearchUriBuilder.buildMapUri(
        location: _istanbul,
        query: 'mosque',
        preferGeoUri: false,
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'www.openstreetmap.org');
      expect(uri.queryParameters['query'], 'mosque Istanbul');
      expect(uri.fragment, contains('map=15/41.01384/28.94966'));
    });
  });

  testWidgets('MosqueFinderScreen launches external maps with selected preset',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final fakeLauncher = _FakeMosqueMapLauncher();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          mosqueMapLauncherProvider.overrideWithValue(fakeLauncher),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('tr'), Locale('en')],
          home: const MosqueFinderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Istanbul'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mosques_preset_fridayMosque')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mosques_open_maps_button')));
    await tester.pumpAndSettle();

    expect(fakeLauncher.lastLocation?.cityName, 'Istanbul');
    expect(fakeLauncher.lastQuery, 'cuma camisi');
  });
}
