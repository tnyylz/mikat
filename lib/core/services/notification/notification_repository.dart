import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';

import 'notification_settings.dart';

/// Persists and restores [NotificationSettings] in [PreferencesStorage].
class NotificationRepository {
  const NotificationRepository(this._storage);

  static const String settingsKey = 'notifications.settings';

  final PreferencesStorage _storage;

  NotificationSettings loadSettings() {
    return NotificationSettings.tryParseJsonString(
      _storage.getString(settingsKey),
    );
  }

  Future<void> saveSettings(NotificationSettings settings) async {
    await _storage.setString(settingsKey, settings.toJsonString());
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(preferencesStorageProvider)),
);
