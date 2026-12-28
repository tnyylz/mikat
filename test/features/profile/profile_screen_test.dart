import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/dhikr/data/dhikr_repository.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/profile/data/local_profile_repository.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';

void main() {
  testWidgets(
      'ProfileScreen edits and persists account-free display name and shows local stats',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
      DhikrRepository.stateKey: const DhikrState(count: 33).toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();

    expect(find.text('Mîkat Yolcusu'), findsOneWidget);
    expect(find.text('33'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_edit_name_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile_name_field')),
      'Tunay',
    );
    await tester.tap(find.byKey(const Key('profile_save_name_button')));
    await tester.pumpAndSettle();

    expect(find.text('Tunay'), findsOneWidget);
    expect(prefs.getString(LocalProfileRepository.displayNameKey), 'Tunay');
  });
}
