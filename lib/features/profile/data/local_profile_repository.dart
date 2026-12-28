import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/profile/domain/local_profile.dart';

/// Reads and writes [LocalProfile] fields in device-only storage.
class LocalProfileRepository {
  const LocalProfileRepository(this._storage);

  static const String displayNameKey = 'profile.display_name';

  final PreferencesStorage _storage;

  LocalProfile loadProfile() {
    final rawName = _storage.getString(displayNameKey)?.trim();
    return LocalProfile(
      displayName: (rawName == null || rawName.isEmpty) ? null : rawName,
    );
  }

  Future<void> saveDisplayName(String? name) async {
    final normalized = name?.trim();
    if (normalized == null || normalized.isEmpty) {
      await _storage.remove(displayNameKey);
    } else {
      await _storage.setString(displayNameKey, normalized);
    }
  }
}

final localProfileRepositoryProvider = Provider<LocalProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(preferencesStorageProvider)),
);
