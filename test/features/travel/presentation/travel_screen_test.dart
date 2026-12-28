import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/features/travel/data/travel_repository.dart';
import 'package:mikat/features/travel/presentation/travel_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

void main() {
  test('bundled duas.json contains verified Diyanet duas and seferilik notes',
      () async {
    final repo = TravelRepository(
      assetLoader: (path) async => File(path).readAsStringSync(),
    );
    final content = await repo.loadContent();

    expect(content.duas, hasLength(4));
    expect(content.seferilikNotes, hasLength(3));
    for (final dua in content.duas) {
      expect(dua.arabicText, isNotEmpty);
      expect(dua.meaningTr, isNotEmpty);
      expect(dua.meaningEn, isNotEmpty);
      expect(dua.source, isNotEmpty);
    }
    for (final note in content.seferilikNotes) {
      expect(note.madhabDifferencesTr, isNotEmpty);
      expect(note.madhabDifferencesEn, isNotEmpty);
      expect(note.source, contains('kurul.diyanet.gov.tr'));
    }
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

  testWidgets(
      'TravelScreen renders bundled Diyanet duas and expandable seferilik notes',
      (WidgetTester tester) async {
    final raw = File(TravelRepository.assetPath).readAsStringSync();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          travelRepositoryProvider.overrideWithValue(
            TravelRepository(assetLoader: (_) async => raw),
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

    expect(find.text('Binek / Taşıt Duası (Zuhruf, 43/13-14)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Seferîliğin Başlangıcı ve Namazların Kısaltılması'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Seferîliğin Başlangıcı ve Namazların Kısaltılması'),
      findsOneWidget,
    );
    expect(find.textContaining('Hanefî mezhebine göre'), findsWidgets);
  });
}
