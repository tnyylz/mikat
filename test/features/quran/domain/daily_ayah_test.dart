import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:mikat/features/quran/data/daily_ayah_repository.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';

void main() {
  test('bundled daily_ayahs.json loads >= 100 verified Tanzil verses',
      () async {
    final repo = DailyAyahRepository(
      assetLoader: (path) async => File(path).readAsStringSync(),
    );
    final items = await repo.loadAll();

    expect(items.length, greaterThanOrEqualTo(100));
    expect(selectDailyAyah(items, DateTime(2026, 4, 15)), isNotNull);
  });

  test('selectDailyAyah rotates sequentially by date with synthetic test data',
      () {
    final syntheticList = <DailyAyah>[
      for (var i = 1; i <= 3; i++)
        DailyAyah(
          surahNumber: i,
          ayahNumber: i,
          surahNameTr: 'TEST VERİSİ SURE $i',
          surahNameEn: 'TEST DATA SURAH $i',
          arabicText: 'TEST VERİSİ METİN $i',
          translationTr: 'TEST VERİSİ MEAL $i',
          translationEn: 'TEST DATA MEANING $i',
          sourceTr: 'TEST VERİSİ KAYNAK',
          sourceEn: 'TEST DATA SOURCE',
        ),
    ];

    final d1 = selectDailyAyah(syntheticList, DateTime(2026, 1, 1))!;
    final d2 = selectDailyAyah(syntheticList, DateTime(2026, 1, 2))!;
    final d3 = selectDailyAyah(syntheticList, DateTime(2026, 1, 3))!;
    final d4 = selectDailyAyah(syntheticList, DateTime(2026, 1, 4))!;

    expect(d1.surahNumber, 1);
    expect(d2.surahNumber, 2);
    expect(d3.surahNumber, 3);
    expect(d4.surahNumber, 1);
  });
}
