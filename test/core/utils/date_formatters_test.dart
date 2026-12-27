import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mikat/core/utils/date_formatters.dart';
import 'package:mikat/l10n/app_localizations_en.dart';
import 'package:mikat/l10n/app_localizations_tr.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });

  test('formatTime24 pads hours and minutes with leading zeros', () {
    expect(AppDateFormatters.formatTime24(DateTime(2026, 4, 15, 5, 8)), '05:08');
    expect(
      AppDateFormatters.formatTime24(DateTime(2026, 4, 15, 19, 45)),
      '19:45',
    );
  });

  test('formatCountdown formats HH:MM:SS and clamps negative durations', () {
    expect(
      AppDateFormatters.formatCountdown(
        const Duration(hours: 2, minutes: 5, seconds: 9),
      ),
      '02:05:09',
    );
    expect(
      AppDateFormatters.formatCountdown(const Duration(seconds: -12)),
      '00:00:00',
    );
  });

  test('formatGregorianDate and formatHijriDate render localized strings', () {
    final trL10n = AppLocalizationsTr();
    final enL10n = AppLocalizationsEn();
    final date = DateTime(2026, 4, 15);

    expect(
      AppDateFormatters.formatGregorianDate(date, localeCode: 'tr'),
      contains('Nisan'),
    );
    expect(
      AppDateFormatters.formatGregorianDate(date, localeCode: 'en'),
      contains('April'),
    );

    final trHijri = AppDateFormatters.formatHijriDate(date, l10n: trL10n);
    final enHijri = AppDateFormatters.formatHijriDate(date, l10n: enL10n);
    expect(trHijri, contains('1447'));
    expect(enHijri, contains('1447'));
  });
}
