import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/features/calendar/data/holy_days_repository.dart';
import 'package:mikat/features/calendar/presentation/holy_days_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });

  test('bundled holy_days.json loads verified 2026-2027 Diyanet entries',
      () async {
    final repo = HolyDaysRepository(
      assetLoader: (path) async => File(path).readAsStringSync(),
    );
    final items = await repo.loadAll();
    expect(items, isNotEmpty);
    expect(items.any((d) => d.dateIso == '2026-02-19'), isTrue);
    expect(items.any((d) => d.dateIso == '2027-02-08'), isTrue);
    expect(
      items.every((d) => d.source.contains('Diyanet')),
      isTrue,
    );
  });

  testWidgets('HolyDaysScreen shows empty state when data is empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          holyDaysRepositoryProvider.overrideWithValue(
            HolyDaysRepository(assetLoader: (_) async => '[]'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HolyDaysScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('holy_days_empty_state')), findsOneWidget);
  });

  testWidgets('HolyDaysScreen renders synthetic test entries', (
    WidgetTester tester,
  ) async {
    final syntheticJson = jsonEncode([
      {
        'date': '2026-06-01',
        'titleTr': 'TEST VERİSİ DİNİ GÜN',
        'titleEn': 'TEST DATA HOLY DAY',
        'source': 'TEST VERİSİ KAYNAK',
      },
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          holyDaysRepositoryProvider.overrideWithValue(
            HolyDaysRepository(assetLoader: (_) async => syntheticJson),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HolyDaysScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TEST VERİSİ DİNİ GÜN'), findsOneWidget);
    expect(find.text('TEST VERİSİ KAYNAK'), findsOneWidget);
  });
}
