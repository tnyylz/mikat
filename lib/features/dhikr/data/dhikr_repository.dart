import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';

/// Persists [DhikrState] in [PreferencesStorage].
class DhikrRepository {
  const DhikrRepository(this._storage);

  static const String stateKey = 'dhikr.state';

  final PreferencesStorage _storage;

  DhikrState loadState() {
    return DhikrState.tryParseJsonString(_storage.getString(stateKey));
  }

  Future<void> saveState(DhikrState state) async {
    await _storage.setString(stateKey, state.toJsonString());
  }
}

final dhikrRepositoryProvider = Provider<DhikrRepository>(
  (ref) => DhikrRepository(ref.watch(preferencesStorageProvider)),
);
