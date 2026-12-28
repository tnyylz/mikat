import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';

Future<PreferencesStorage> _createTestStorage() async {
  SharedPreferences.setMockInitialValues({
    OnboardingRepository.completedKey: true,
  });
  final prefs = await SharedPreferences.getInstance();
  return PreferencesStorage(prefs);
}

void main() {
  testWidgets('MikatApp renders Turkish labels when locale is tr', (
    WidgetTester tester,
  ) async {
    final storage = await _createTestStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
        ],
        child: const MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Ana Sayfa'), findsWidgets);
  });

  testWidgets('MikatApp renders English labels when locale is en', (
    WidgetTester tester,
  ) async {
    final storage = await _createTestStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
        ],
        child: const MikatApp(locale: Locale('en')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('MikatApp falls back to English for non-Turkish locale', (
    WidgetTester tester,
  ) async {
    final storage = await _createTestStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
        ],
        child: const MikatApp(locale: Locale('de')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });
}
