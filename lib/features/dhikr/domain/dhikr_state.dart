import 'dart:convert';

/// Preset target modes for the Dhikr counter (`33`, `99`, or `free`).
enum DhikrTarget {
  thirtyThree(33),
  ninetyNine(99),
  free(null);

  const DhikrTarget(this.limit);

  final int? limit;

  static DhikrTarget fromStorage(String? raw) {
    for (final value in DhikrTarget.values) {
      if (value.name == raw) return value;
    }
    return DhikrTarget.thirtyThree;
  }
}

/// Persisted state of the Dhikr counter.
class DhikrState {
  const DhikrState({
    this.count = 0,
    this.target = DhikrTarget.thirtyThree,
    this.vibrationEnabled = true,
  });

  final int count;
  final DhikrTarget target;
  final bool vibrationEnabled;

  static DhikrState tryParseJsonString(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const DhikrState();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final count = ((map['count'] as num?)?.toInt() ?? 0);
      return DhikrState(
        count: count < 0 ? 0 : count,
        target: DhikrTarget.fromStorage(map['target'] as String?),
        vibrationEnabled: (map['vibrationEnabled'] as bool?) ?? true,
      );
    } on FormatException {
      return const DhikrState();
    } on TypeError {
      return const DhikrState();
    }
  }

  DhikrState copyWith({
    int? count,
    DhikrTarget? target,
    bool? vibrationEnabled,
  }) {
    return DhikrState(
      count: count ?? this.count,
      target: target ?? this.target,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }

  String toJsonString() => jsonEncode(<String, dynamic>{
        'count': count,
        'target': target.name,
        'vibrationEnabled': vibrationEnabled,
      });
}
