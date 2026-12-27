import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/core/services/ads/ad_consent_service.dart';
import 'package:mikat/core/services/ads/ad_constants.dart';

/// Controls whether banner ads may be attempted in the current environment.
///
/// Overridable in widget tests when needed.
final adsEnabledProvider = Provider<bool>((ref) => true);

/// Bottom banner widget placed strictly on Home and Tools screens.
class MikatBannerAd extends ConsumerStatefulWidget {
  const MikatBannerAd({super.key = const Key('mikat_banner_ad')});

  @override
  ConsumerState<MikatBannerAd> createState() => _MikatBannerAdState();
}

class _MikatBannerAdState extends ConsumerState<MikatBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _loadAttempted = false;

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _maybeLoadAd() {
    if (_loadAttempted) return;
    if (!ref.read(adsEnabledProvider)) return;
    final consent = ref.read(adConsentControllerProvider);
    if (!consent.canRequestAds) return;

    _loadAttempted = true;
    try {
      final ad = BannerAd(
        adUnitId: AdConstants.testAndroidBannerUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (!mounted) return;
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
          },
        ),
      );
      _bannerAd = ad;
      ad.load();
    } on Object {
      // Safe fallback in headless widget tests or unsupported platforms.
      _bannerAd = null;
      _isLoaded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(adConsentControllerProvider);
    _maybeLoadAd();

    final ad = _bannerAd;
    if (!_isLoaded || ad == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: Center(
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}
