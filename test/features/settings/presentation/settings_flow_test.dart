import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/presentation/quran_controller.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';

void main() {
  testWidgets('navigates across all 5 tabs in order', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final labels = navBar.destinations
        .cast<NavigationDestination>()
        .map((d) => d.label)
        .toList();
    expect(labels, ['Home', 'Qibla', 'Quran', 'Tools', 'Settings']);

    await tester.tap(find.text('Qibla'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('qibla_select_location_button')), findsOneWidget);

    await tester.tap(find.text('Quran'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Fatihah'), findsOneWidget);

    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Dhikr Counter'), findsOneWidget);
    expect(find.text('Monthly Schedule'), findsOneWidget);
    expect(find.text('Holy Days'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('switches language live and persists selection', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('language_option_tr')));
    await tester.tap(find.byKey(const Key('language_option_tr')));
    await tester.pumpAndSettle();

    var navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    var labels = navBar.destinations
        .cast<NavigationDestination>()
        .map((d) => d.label)
        .toList();
    expect(labels, ['Ana Sayfa', 'Kıble', "Kur'an", 'Araçlar', 'Ayarlar']);
    expect(prefs.getString(SettingsRepository.languageKey), 'tr');

    await tester.ensureVisible(find.byKey(const Key('language_option_en')));
    await tester.tap(find.byKey(const Key('language_option_en')));
    await tester.pumpAndSettle();

    navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    labels = navBar.destinations
        .cast<NavigationDestination>()
        .map((d) => d.label)
        .toList();
    expect(labels, ['Home', 'Qibla', 'Quran', 'Tools', 'Settings']);
    expect(prefs.getString(SettingsRepository.languageKey), 'en');
  });

  testWidgets('switches theme brightness live and persists across rebuild', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
      SettingsRepository.themeKey: 'light',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('theme_option_dark')));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );
    expect(prefs.getString(SettingsRepository.themeKey), 'dark');

    // Rebuild with a fresh ProviderScope to verify persisted preference loads.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('restarted_scope'),
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          quranSummariesProvider.overrideWith(
            (ref) async => const [
              QuranSurahSummary(
                number: 1,
                nameArabic: 'الفاتحة',
                nameTr: 'Fatiha',
                nameEn: 'Al-Fatihah',
                ayahCount: 7,
              ),
            ],
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.dark,
    );

    // Switch back to light and confirm update.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('theme_option_light')));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(NavigationBar))).brightness,
      Brightness.light,
    );
    expect(prefs.getString(SettingsRepository.themeKey), 'light');
  });
}
