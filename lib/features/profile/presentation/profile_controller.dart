import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/profile/data/local_profile_repository.dart';
import 'package:mikat/features/profile/domain/local_profile.dart';

/// Manages the user's account-free local profile settings.
class ProfileController extends Notifier<LocalProfile> {
  @override
  LocalProfile build() {
    return ref.watch(localProfileRepositoryProvider).loadProfile();
  }

  Future<void> setDisplayName(String? name) async {
    final normalized = name?.trim();
    state = LocalProfile(
      displayName: (normalized == null || normalized.isEmpty) ? null : normalized,
    );
    await ref.read(localProfileRepositoryProvider).saveDisplayName(normalized);
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, LocalProfile>(ProfileController.new);
