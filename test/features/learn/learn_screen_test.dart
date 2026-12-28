import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/features/learn/data/learn_repository.dart';
import 'package:mikat/features/learn/presentation/learn_screen.dart';
import 'package:mikat/l10n/app_localizations.dart';

void main() {
  test('bundled learn_guides.json intentionally has empty guides array until verified',
      () {
    final file = File('assets/data/learn_guides.json');
    expect(file.existsSync(), isTrue);
    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    expect(map['guides'], isEmpty);
  });

  testWidgets('LearnScreen shows empty state when guides list is empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnRepositoryProvider.overrideWithValue(
            LearnRepository(assetLoader: (_) async => '{"guides": []}'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('tr'), Locale('en')],
          home: const LearnScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('learn_empty_state')), findsOneWidget);
  });

  testWidgets('LearnScreen filters categories and steps through test guide', (
    WidgetTester tester,
  ) async {
    final fakeJson = jsonEncode({
      'guides': [
        {
          'id': 'test_wudu',
          'category': 'wudu',
          'titleTr': 'TEST VERİSİ Abdest',
          'titleEn': 'TEST DATA Wudu',
          'sourceTr': 'TEST VERİSİ Kaynak',
          'sourceEn': 'TEST DATA Source',
          'steps': [
            {
              'stepNumber': 1,
              'titleTr': 'TEST VERİSİ Adım 1',
              'titleEn': 'TEST DATA Step 1',
              'instructionTr': 'TEST VERİSİ Açıklama 1',
              'instructionEn': 'TEST DATA Instruction 1',
            },
            {
              'stepNumber': 2,
              'titleTr': 'TEST VERİSİ Adım 2',
              'titleEn': 'TEST DATA Step 2',
              'instructionTr': 'TEST VERİSİ Açıklama 2',
              'instructionEn': 'TEST DATA Instruction 2',
            },
          ],
        },
        {
          'id': 'test_prayer',
          'category': 'prayer',
          'titleTr': 'TEST VERİSİ Namaz',
          'titleEn': 'TEST DATA Prayer',
          'sourceTr': 'TEST VERİSİ Kaynak',
          'sourceEn': 'TEST DATA Source',
          'steps': [
            {
              'stepNumber': 1,
              'titleTr': 'TEST VERİSİ Namaz Adım 1',
              'titleEn': 'TEST DATA Prayer Step 1',
              'transliteration': 'TEST VERİSİ OKUNUŞ',
            },
          ],
        },
      ],
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnRepositoryProvider.overrideWithValue(
            LearnRepository(assetLoader: (_) async => fakeJson),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('tr'), Locale('en')],
          home: const LearnScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TEST VERİSİ Adım 1'), findsOneWidget);
    expect(find.text('%50 Tamamlandı'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('learn_next_step_button')));
    await tester.pumpAndSettle();
    expect(find.text('TEST VERİSİ Adım 2'), findsOneWidget);
    expect(find.text('%100 Tamamlandı'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 250));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('learn_filter_prayer')));
    await tester.pumpAndSettle();
    expect(find.text('TEST VERİSİ Namaz Adım 1'), findsOneWidget);
  });
}
