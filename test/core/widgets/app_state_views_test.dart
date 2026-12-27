import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/widgets/app_state_views.dart';
import 'package:mikat/l10n/app_localizations.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('AppLoadingView renders indicator and localized message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(const AppLoadingView(), locale: const Locale('tr')),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Yükleniyor...'), findsOneWidget);
  });

  testWidgets('AppErrorView renders details and handles retry tap', (
    WidgetTester tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      _wrapWithApp(
        AppErrorView(
          details: 'Network unavailable',
          onRetry: () => retried = true,
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Network unavailable'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('AppEmptyView renders title and optional subtitle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const AppEmptyView(
          subtitle: 'Check back later',
        ),
      ),
    );

    expect(find.text('Nothing to show yet'), findsOneWidget);
    expect(find.text('Check back later'), findsOneWidget);
  });

  testWidgets('AppPermissionRequiredView renders explanation and action', (
    WidgetTester tester,
  ) async {
    var requested = false;

    await tester.pumpWidget(
      _wrapWithApp(
        AppPermissionRequiredView(
          description: 'Location is used to calculate prayer times.',
          onRequestPermission: () => requested = true,
        ),
      ),
    );

    expect(find.text('Permission required'), findsOneWidget);
    expect(
      find.text('Location is used to calculate prayer times.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Grant permission'));
    await tester.pump();
    expect(requested, isTrue);
  });
}
