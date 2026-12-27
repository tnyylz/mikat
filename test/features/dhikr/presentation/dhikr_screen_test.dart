import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/dhikr/data/dhikr_repository.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';
import 'package:mikat/features/dhikr/presentation/dhikr_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

void main() {
  testWidgets(
      'DhikrScreen increments, changes target/vibration, persists, and confirms reset',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const DhikrScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dhikr_count_text')), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dhikr_tap_area')));
    await tester.tap(find.byKey(const Key('dhikr_tap_area')));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dhikr_target_ninetyNine')));
    await tester.tap(find.byKey(const Key('dhikr_vibration_switch')));
    await tester.pumpAndSettle();

    final repo = DhikrRepository(storage);
    final saved = repo.loadState();
    expect(saved.count, 2);
    expect(saved.target, DhikrTarget.ninetyNine);
    expect(saved.vibrationEnabled, isFalse);

    // Reset requires confirmation dialog.
    await tester.tap(find.byKey(const Key('dhikr_reset_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dhikr_reset_confirm')), findsOneWidget);

    await tester.tap(find.byKey(const Key('dhikr_reset_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    expect(repo.loadState().count, 0);
  });
}
