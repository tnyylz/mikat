import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around [SharedPreferences] for local key-value storage.
class PreferencesStorage {
  const PreferencesStorage(this._preferences);

  final SharedPreferences _preferences;

  String? getString(String key) => _preferences.getString(key);

  Future<bool> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  bool? getBool(String key) => _preferences.getBool(key);

  Future<bool> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  Future<bool> remove(String key) => _preferences.remove(key);
}

/// Must be overridden at app startup in `ProviderScope` with an initialized
/// [PreferencesStorage] instance.
final preferencesStorageProvider = Provider<PreferencesStorage>(
  (ref) => throw UnimplementedError(
    'preferencesStorageProvider must be overridden in ProviderScope',
  ),
);
