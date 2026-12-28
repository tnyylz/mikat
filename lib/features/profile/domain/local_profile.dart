import 'package:flutter/foundation.dart';

/// Local, account-free user profile persisted only on the device.
@immutable
class LocalProfile {
  const LocalProfile({this.displayName});

  final String? displayName;

  bool get hasDisplayName =>
      displayName != null && displayName!.trim().isNotEmpty;

  LocalProfile copyWith({
    String? displayName,
    bool clearDisplayName = false,
  }) {
    return LocalProfile(
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is LocalProfile && other.displayName == displayName);
  }

  @override
  int get hashCode => displayName.hashCode;
}
