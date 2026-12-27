import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Abstraction for sharing rendered PNG ayah cards.
abstract interface class AyahShareService {
  Future<void> shareImageBytes({
    required Uint8List pngBytes,
    required String fileName,
    required String shareText,
  });
}

/// Platform implementation writing PNG bytes to temp storage and invoking
/// `share_plus`.
class SharePlusAyahShareService implements AyahShareService {
  const SharePlusAyahShareService();

  @override
  Future<void> shareImageBytes({
    required Uint8List pngBytes,
    required String fileName,
    required String shareText,
  }) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pngBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: shareText,
      ),
    );
  }
}

final ayahShareServiceProvider = Provider<AyahShareService>(
  (ref) => const SharePlusAyahShareService(),
);
