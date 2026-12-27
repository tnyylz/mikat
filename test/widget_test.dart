import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/app.dart';

void main() {
  testWidgets('MikatApp renders Turkish labels when locale is tr', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Ana Sayfa'), findsOneWidget);
  });

  testWidgets('MikatApp renders English labels when locale is en', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MikatApp(locale: Locale('en')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('MikatApp falls back to English for non-Turkish locale', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MikatApp(locale: Locale('de')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mîkat'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
