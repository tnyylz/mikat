import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/travel/domain/travel_content.dart';

typedef TravelAssetLoader = Future<String> Function(String assetPath);

/// Loads verified travel duas and seferilik notes from `assets/data/duas.json`.
class TravelRepository {
  TravelRepository({TravelAssetLoader? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String assetPath = 'assets/data/duas.json';

  final TravelAssetLoader _assetLoader;

  Future<TravelContent> loadContent() async {
    final raw = await _assetLoader(assetPath);
    if (raw.trim().isEmpty) {
      return const TravelContent(duas: [], seferilikNotes: []);
    }

    final map = jsonDecode(raw) as Map<String, dynamic>;
    final rawDuas = (map['duas'] as List<dynamic>?) ?? const <dynamic>[];
    final rawNotes =
        (map['seferilikNotes'] as List<dynamic>?) ?? const <dynamic>[];

    return TravelContent(
      duas: rawDuas
          .map((item) => TravelDua.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      seferilikNotes: rawNotes
          .map((item) => SeferilikNote.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

final travelRepositoryProvider = Provider<TravelRepository>(
  (ref) => TravelRepository(),
);

final travelContentProvider = FutureProvider<TravelContent>(
  (ref) => ref.watch(travelRepositoryProvider).loadContent(),
);
