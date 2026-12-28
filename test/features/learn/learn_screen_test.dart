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
  test('bundled learn_guides.json contains verified Diyanet guides in TR and EN',
      () {
    final file = File('assets/data/learn_guides.json');
    expect(file.existsSync(), isTrue);
    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final guides = (map['guides'] as List<dynamic>).cast<Map<String, dynamic>>();

    expect(guides.length, 3);
    expect(
      guides.map((g) => g['id']),
      ['diyanet_wudu', 'diyanet_tayammum', 'diyanet_fajr_fard'],
    );
    for (final guide in guides) {
      expect(guide['sourceTr'].toString(), contains('namaz.diyanet.gov.tr'));
      expect(guide['sourceEn'].toString(), contains('namaz.diyanet.gov.tr'));
      final steps = guide['steps'] as List<dynamic>;
      expect(steps, isNotEmpty);
      for (final step in steps.cast<Map<String, dynamic>>()) {
        expect(step['titleTr'].toString(), isNotEmpty);
        expect(step['titleEn'].toString(), isNotEmpty);
        expect(step['instructionTr'].toString(), isNotEmpty);
        expect(step['instructionEn'].toString(), isNotEmpty);
      }
    }
  });

  testWidgets('LearnScreen renders empty state when repository returns empty',
      (WidgetTester tester) async {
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

  testWidgets(
      'LearnScreen steps through bundled Diyanet Wudu and Prayer guides',
      (WidgetTester tester) async {
    final jsonContent = File('assets/data/learn_guides.json').readAsStringSync();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnRepositoryProvider.overrideWithValue(
            LearnRepository(assetLoader: (_) async => jsonContent),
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

    expect(find.text('Niyet ve Besmele'), findsOneWidget);
    expect(find.text('Adım 1 / 12'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('learn_next_step_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('learn_next_step_button')));
    await tester.pumpAndSettle();
    expect(find.text('Elleri Yıkamak'), findsOneWidget);
    expect(find.text('Adım 2 / 12'), findsOneWidget);

    await tester.tap(find.byKey(const Key('learn_filter_prayer')));
    await tester.pumpAndSettle();
    expect(find.text('Kıbleye Yönelme ve Niyet'), findsOneWidget);
    expect(find.text('Adım 1 / 10'), findsOneWidget);
  });

  testWidgets('LearnScreen renders English translation when locale is en', (
    WidgetTester tester,
  ) async {
    final jsonContent = File('assets/data/learn_guides.json').readAsStringSync();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnRepositoryProvider.overrideWithValue(
            LearnRepository(assetLoader: (_) async => jsonContent),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('tr'), Locale('en')],
          home: const LearnScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Intention & Bismillah'), findsOneWidget);
    expect(find.text('Step 1 of 12'), findsOneWidget);
  });
}
