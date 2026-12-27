import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/calendar/domain/holy_day.dart';

typedef HolyDaysAssetLoader = Future<String> Function(String assetPath);

/// Loads verified religious days from `assets/data/holy_days.json`.
class HolyDaysRepository {
  HolyDaysRepository({HolyDaysAssetLoader? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String assetPath = 'assets/data/holy_days.json';

  final HolyDaysAssetLoader _assetLoader;

  Future<List<HolyDay>> loadAll() async {
    final raw = await _assetLoader(assetPath);
    if (raw.trim().isEmpty) return const <HolyDay>[];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded
        .map((item) => HolyDay.fromJson(item as Map<String, dynamic>))
        .toList();
    items.sort((a, b) => a.dateIso.compareTo(b.dateIso));
    return List<HolyDay>.unmodifiable(items);
  }
}

final holyDaysRepositoryProvider = Provider<HolyDaysRepository>(
  (ref) => HolyDaysRepository(),
);

final holyDaysListProvider = FutureProvider<List<HolyDay>>(
  (ref) => ref.watch(holyDaysRepositoryProvider).loadAll(),
);
