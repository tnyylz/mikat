import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/learn/domain/learn_guide.dart';

typedef LearnAssetLoader = Future<String> Function(String assetPath);

/// Loads verified offline wudu and prayer guides from `assets/data/learn_guides.json`.
class LearnRepository {
  LearnRepository({LearnAssetLoader? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String assetPath = 'assets/data/learn_guides.json';

  final LearnAssetLoader _assetLoader;

  Future<List<LearnGuide>> loadGuides() async {
    final raw = await _assetLoader(assetPath);
    if (raw.trim().isEmpty) {
      return const [];
    }

    final map = jsonDecode(raw) as Map<String, dynamic>;
    final rawGuides = (map['guides'] as List<dynamic>?) ?? const <dynamic>[];
    return rawGuides
        .map((item) => LearnGuide.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}

final learnRepositoryProvider = Provider<LearnRepository>(
  (ref) => LearnRepository(),
);

final learnGuidesProvider = FutureProvider<List<LearnGuide>>(
  (ref) => ref.watch(learnRepositoryProvider).loadGuides(),
);
