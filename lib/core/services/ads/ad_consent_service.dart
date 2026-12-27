import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Immutable snapshot of UMP consent and Mobile Ads initialization state.
class AdConsentStatus {
  const AdConsentStatus({
    this.canRequestAds = false,
    this.privacyOptionsRequired = false,
    this.isInitialized = false,
    this.lastError,
  });

  final bool canRequestAds;
  final bool privacyOptionsRequired;
  final bool isInitialized;
  final String? lastError;

  AdConsentStatus copyWith({
    bool? canRequestAds,
    bool? privacyOptionsRequired,
    bool? isInitialized,
    String? lastError,
    bool clearError = false,
  }) {
    return AdConsentStatus(
      canRequestAds: canRequestAds ?? this.canRequestAds,
      privacyOptionsRequired:
          privacyOptionsRequired ?? this.privacyOptionsRequired,
      isInitialized: isInitialized ?? this.isInitialized,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AdConsentStatus &&
        other.canRequestAds == canRequestAds &&
        other.privacyOptionsRequired == privacyOptionsRequired &&
        other.isInitialized == isInitialized &&
        other.lastError == lastError;
  }

  @override
  int get hashCode => Object.hash(
        canRequestAds,
        privacyOptionsRequired,
        isInitialized,
        lastError,
      );
}

/// Abstraction for UMP consent gathering and Mobile Ads SDK initialization.
abstract interface class AdConsentService {
  Future<AdConsentStatus> gatherConsentAndInitializeAds();
  Future<AdConsentStatus> showPrivacyOptionsForm();
  Future<AdConsentStatus> currentStatus();
}

/// Production UMP + AdMob implementation backed by `google_mobile_ads`.
class GoogleAdConsentService implements AdConsentService {
  bool _mobileAdsInitialized = false;

  @override
  Future<AdConsentStatus> gatherConsentAndInitializeAds() async {
    try {
      final completer = Completer<String?>();
      runZonedGuarded(
        () {
          ConsentInformation.instance.requestConsentInfoUpdate(
            ConsentRequestParameters(),
            () async {
              try {
                await ConsentForm.loadAndShowConsentFormIfRequired(
                  (formError) {
                    if (!completer.isCompleted) {
                      completer.complete(formError?.message);
                    }
                  },
                );
              } on Object catch (e) {
                if (!completer.isCompleted) {
                  completer.complete(e.toString());
                }
              }
            },
            (formError) {
              if (!completer.isCompleted) {
                completer.complete(formError.message);
              }
            },
          );
        },
        (error, _) {
          if (!completer.isCompleted) {
            completer.complete(error.toString());
          }
        },
      );

      final formError = await completer.future;
      final status = await _readStatus(error: formError);
      if (status.canRequestAds) {
        await _ensureMobileAdsInitialized();
      }
      return status.copyWith(isInitialized: true);
    } on Object catch (e) {
      return AdConsentStatus(
        canRequestAds: false,
        privacyOptionsRequired: false,
        isInitialized: true,
        lastError: e.toString(),
      );
    }
  }

  @override
  Future<AdConsentStatus> showPrivacyOptionsForm() async {
    try {
      final completer = Completer<String?>();
      await ConsentForm.showPrivacyOptionsForm((formError) {
        if (!completer.isCompleted) {
          completer.complete(formError?.message);
        }
      });
      final formError = await completer.future;
      final status = await _readStatus(error: formError);
      if (status.canRequestAds) {
        await _ensureMobileAdsInitialized();
      }
      return status.copyWith(isInitialized: true);
    } on Object catch (e) {
      return AdConsentStatus(
        canRequestAds: false,
        privacyOptionsRequired: false,
        isInitialized: true,
        lastError: e.toString(),
      );
    }
  }

  @override
  Future<AdConsentStatus> currentStatus() async {
    try {
      final status = await _readStatus();
      return status.copyWith(isInitialized: true);
    } on Object catch (e) {
      return AdConsentStatus(
        canRequestAds: false,
        privacyOptionsRequired: false,
        isInitialized: true,
        lastError: e.toString(),
      );
    }
  }

  Future<AdConsentStatus> _readStatus({String? error}) async {
    final canRequest = await ConsentInformation.instance.canRequestAds();
    final privacyStatus =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    return AdConsentStatus(
      canRequestAds: canRequest,
      privacyOptionsRequired:
          privacyStatus == PrivacyOptionsRequirementStatus.required,
      isInitialized: true,
      lastError: error,
    );
  }

  Future<void> _ensureMobileAdsInitialized() async {
    if (_mobileAdsInitialized) return;
    await MobileAds.instance.initialize();
    _mobileAdsInitialized = true;
  }
}

final adConsentServiceProvider = Provider<AdConsentService>((ref) {
  return GoogleAdConsentService();
});

class AdConsentController extends Notifier<AdConsentStatus> {
  @override
  AdConsentStatus build() => const AdConsentStatus();

  Future<void> initialize() async {
    final status =
        await ref.read(adConsentServiceProvider).gatherConsentAndInitializeAds();
    state = status;
  }

  Future<AdConsentStatus> openPrivacyOptions() async {
    final status =
        await ref.read(adConsentServiceProvider).showPrivacyOptionsForm();
    state = status;
    return status;
  }
}

final adConsentControllerProvider =
    NotifierProvider<AdConsentController, AdConsentStatus>(
  AdConsentController.new,
);
