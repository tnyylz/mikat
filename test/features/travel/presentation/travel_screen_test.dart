import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/features/travel/data/travel_repository.dart';
import 'package:mikat/features/travel/presentation/travel_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

void main() {
  test('bundled duas.json is empty until verified data is added', () async {
    final repo = TravelRepository(
      assetLoader: (path) async => File(path).readAsStringSync(),
    );
    final content = await repo.loadContent();
    expect(content.isEmpty, isTrue);
  });

  testWidgets('TravelScreen shows empty state when data is empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          travelRepositoryProvider.overrideWithValue(
            TravelRepository(
              assetLoader: (_) async => '{"duas":[],"seferilikNotes":[]}',
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const TravelScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('travel_empty_state')), findsOneWidget);
  });

  testWidgets('TravelScreen renders synthetic duas and seferilik notes', (
    WidgetTester tester,
  ) async {
    final syntheticJson = jsonEncode({
      'duas': [
        {
          'titleTr': 'TEST VERİSİ DUA BAŞLIK',
          'titleEn': 'TEST DATA DUA TITLE',
          'arabicText': 'TEST VERİSİ DUA ARAPÇA',
          'transliteration': 'TEST VERİSİ OKUNUŞ',
          'meaningTr': 'TEST VERİSİ DUA ANLAM',
          'meaningEn': 'TEST DATA DUA MEANING',
          'source': 'TEST VERİSİ DUA KAYNAK',
        },
      ],
      'seferilikNotes': [
        {
          'titleTr': 'TEST VERİSİ SEFERİLİK',
          'titleEn': 'TEST DATA SEFERILIK',
          'bodyTr': 'TEST VERİSİ AÇIKLAMA',
          'bodyEn': 'TEST DATA BODY',
          'madhabDifferencesTr': 'TEST VERİSİ MEZHEP FARKI',
          'madhabDifferencesEn': 'TEST DATA MADHAB DIFF',
          'source': 'TEST VERİSİ SEFERİLİK KAYNAK',
        },
      ],
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          travelRepositoryProvider.overrideWithValue(
            TravelRepository(assetLoader: (_) async => syntheticJson),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const TravelScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TEST VERİSİ DUA BAŞLIK'), findsOneWidget);
    expect(find.text('TEST VERİSİ DUA ARAPÇA'), findsOneWidget);
    expect(find.text('TEST VERİSİ SEFERİLİK'), findsOneWidget);
    expect(find.text('TEST VERİSİ MEZHEP FARKI'), findsOneWidget);
  });
}
