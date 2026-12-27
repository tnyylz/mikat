import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Abstraction for sharing rendered PNG ayah cards.
abstract interface class AyahShareService {
  Future<void> shareImageBytes({
    required Uint8List pngBytes,
    required String fileName,
    required String shareText,
  });
}

/// Platform implementation sharing PNG bytes via `share_plus`.
class SharePlusAyahShareService implements AyahShareService {
  const SharePlusAyahShareService();

  @override
  Future<void> shareImageBytes({
    required Uint8List pngBytes,
    required String fileName,
    required String shareText,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(
            pngBytes,
            name: fileName,
            mimeType: 'image/png',
          ),
        ],
        text: shareText,
      ),
    );
  }
}

final ayahShareServiceProvider = Provider<AyahShareService>(
  (ref) => const SharePlusAyahShareService(),
);
