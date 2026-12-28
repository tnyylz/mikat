import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/features/mosques/domain/mosque_search_uri_builder.dart';

/// Abstraction for launching the device's maps app or browser for mosque search.
abstract interface class MosqueMapLauncher {
  Future<bool> openNearbyMosques({
    required UserLocation? location,
    required String query,
  });
}

class UrlLauncherMosqueMapLauncher implements MosqueMapLauncher {
  const UrlLauncherMosqueMapLauncher();

  @override
  Future<bool> openNearbyMosques({
    required UserLocation? location,
    required String query,
  }) async {
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final primaryUri = MosqueSearchUriBuilder.buildMapUri(
      location: location,
      query: query,
      preferGeoUri: isAndroid,
    );

    if (await launchUrl(primaryUri, mode: LaunchMode.externalApplication)) {
      return true;
    }

    // Fallback to OpenStreetMap web link when no native geo: handler exists.
    final fallbackUri = MosqueSearchUriBuilder.buildMapUri(
      location: location,
      query: query,
      preferGeoUri: false,
    );
    return launchUrl(fallbackUri, mode: LaunchMode.platformDefault);
  }
}

final mosqueMapLauncherProvider = Provider<MosqueMapLauncher>(
  (ref) => const UrlLauncherMosqueMapLauncher(),
);
