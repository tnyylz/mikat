import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/dhikr/data/dhikr_repository.dart';
import 'package:mikat/features/dhikr/domain/dhikr_state.dart';

/// Manages Dhikr counter increments, target mode, haptic feedback, and resets.
class DhikrController extends Notifier<DhikrState> {
  @override
  DhikrState build() {
    return ref.watch(dhikrRepositoryProvider).loadState();
  }

  Future<void> increment() async {
    final next = state.copyWith(count: state.count + 1);
    final shouldVibrate = state.vibrationEnabled;
    state = next;
    if (shouldVibrate) {
      HapticFeedback.lightImpact();
    }
    await ref.read(dhikrRepositoryProvider).saveState(next);
  }

  Future<void> setTarget(DhikrTarget target) async {
    await _update(state.copyWith(target: target));
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _update(state.copyWith(vibrationEnabled: enabled));
  }

  Future<void> reset() async {
    await _update(state.copyWith(count: 0));
  }

  Future<void> _update(DhikrState next) async {
    state = next;
    await ref.read(dhikrRepositoryProvider).saveState(next);
  }
}

final dhikrControllerProvider = NotifierProvider<DhikrController, DhikrState>(
  DhikrController.new,
);
