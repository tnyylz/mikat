import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/l10n/locale_resolution.dart';

void main() {
  group('resolveAppLocale', () {
    test('returns tr when device primary locale is Turkish', () {
      expect(
        resolveAppLocale(const [Locale('tr', 'TR')]),
        const Locale('tr'),
      );
    });

    test('returns en when device primary locale is English', () {
      expect(
        resolveAppLocale(const [Locale('en', 'US')]),
        const Locale('en'),
      );
    });

    test('returns en when device primary locale is not Turkish', () {
      expect(
        resolveAppLocale(const [Locale('de', 'DE'), Locale('tr', 'TR')]),
        const Locale('en'),
      );
      expect(
        resolveAppLocale(const [Locale('ar', 'SA')]),
        const Locale('en'),
      );
    });

    test('returns en when device locale list is null or empty', () {
      expect(resolveAppLocale(null), const Locale('en'));
      expect(resolveAppLocale(const []), const Locale('en'));
    });

    test('preferredLocale overrides device locale when supported', () {
      expect(
        resolveAppLocale(
          const [Locale('en', 'US')],
          preferredLocale: const Locale('tr'),
        ),
        const Locale('tr'),
      );
      expect(
        resolveAppLocale(
          const [Locale('tr', 'TR')],
          preferredLocale: const Locale('en'),
        ),
        const Locale('en'),
      );
    });

    test('ignores unsupported preferredLocale and falls back by device rule',
        () {
      expect(
        resolveAppLocale(
          const [Locale('tr', 'TR')],
          preferredLocale: const Locale('fr'),
        ),
        const Locale('tr'),
      );
      expect(
        resolveAppLocale(
          const [Locale('de', 'DE')],
          preferredLocale: const Locale('fr'),
        ),
        const Locale('en'),
      );
    });
  });
}
