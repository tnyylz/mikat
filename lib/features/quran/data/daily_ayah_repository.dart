import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/quran/domain/daily_ayah.dart';

typedef DailyAyahAssetLoader = Future<String> Function(String assetPath);

/// Loads curated daily ayahs from bundled offline JSON.
class DailyAyahRepository {
  DailyAyahRepository({DailyAyahAssetLoader? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String assetPath = 'assets/data/daily_ayahs.json';

  final DailyAyahAssetLoader _assetLoader;
  List<DailyAyah>? _cached;

  Future<List<DailyAyah>> loadAll() async {
    if (_cached != null) return _cached!;

    final raw = await _assetLoader(assetPath);
    if (raw.trim().isEmpty) {
      return _cached = const <DailyAyah>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return _cached = decoded
        .map((item) => DailyAyah.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}

final dailyAyahRepositoryProvider = Provider<DailyAyahRepository>(
  (ref) => DailyAyahRepository(),
);

final dailyAyahListProvider = FutureProvider<List<DailyAyah>>(
  (ref) => ref.watch(dailyAyahRepositoryProvider).loadAll(),
);
