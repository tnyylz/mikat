import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mikat/app/router/app_router.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/app/theme/app_tokens.dart';
import 'package:mikat/features/quran/data/ayah_share_service.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/l10n/app_localizations.dart';

/// Ad-free visual card used both on Home and as the rendered PNG share image.
class DailyAyahShareCard extends StatelessWidget {
  const DailyAyahShareCard({
    super.key,
    required this.ayah,
    required this.localeCode,
    this.shareAction,
    this.readSurahAction,
  });

  final DailyAyah ayah;
  final String localeCode;
  final VoidCallback? shareAction;
  final VoidCallback? readSurahAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;

    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: themeColors.card,
        gradient: isDark
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFAFBF1),
                  Color(0xFFFFFFFF),
                  Color(0xFFEDF7ED),
                ],
              ),
        borderRadius: AppTokens.cardBorderRadiusLg,
        border: Border.all(color: themeColors.border),
        boxShadow: AppTokens.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _GeometricVerseWatermarkPainter(
                  accentColor: AppColors.sage.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.18),
                        borderRadius: AppTokens.pillBorderRadius,
                      ),
                      child: Text(
                        '${ayah.surahNameForLocale(localeCode)} ${ayah.surahNumber}:${ayah.ayahNumber}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (shareAction != null)
                      Material(
                        color: themeColors.iconWell,
                        shape: const CircleBorder(),
                        child: IconButton(
                          key: const Key('daily_ayah_share_button'),
                          onPressed: shareAction,
                          tooltip: l10n.homeShareAyahAction,
                          icon: Icon(
                            Icons.share_outlined,
                            size: 20,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48, height: 48),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    ayah.arabicText,
                    textAlign: TextAlign.right,
                    style: AppTheme.arabicTextStyle(
                      fontSize: 22,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Text(
                  ayah.translationForLocale(localeCode),
                  style: AppTheme.serifItalicStyle(
                    fontSize: 21,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppTokens.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ayah.sourceForLocale(localeCode),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: themeColors.mutedText,
                        ),
                      ),
                    ),
                    Text(
                      l10n.shareAyahSignature,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (readSurahAction != null) ...[
                  const SizedBox(height: AppTokens.spaceSm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('daily_ayah_read_surah_button'),
                      onPressed: readSurahAction,
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: Text(l10n.homeReadSurahAction),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GeometricVerseWatermarkPainter extends CustomPainter {
  const _GeometricVerseWatermarkPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.85, size.height * 0.45);
    final paint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final radius in const [36.0, 56.0, 76.0]) {
      canvas.drawCircle(center, radius, paint);
    }
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final end = Offset(
        center.dx + math.cos(angle) * 76,
        center.dy + math.sin(angle) * 76,
      );
      canvas.drawLine(center, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricVerseWatermarkPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

/// Home screen section wrapping [DailyAyahShareCard] with "View All" Quran link
/// and PNG image sharing.
class DailyAyahHomeSection extends ConsumerStatefulWidget {
  const DailyAyahHomeSection({
    super.key,
    required this.ayah,
  });

  final DailyAyah ayah;

  @override
  ConsumerState<DailyAyahHomeSection> createState() =>
      _DailyAyahHomeSectionState();
}

class _DailyAyahHomeSectionState extends ConsumerState<DailyAyahHomeSection> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _handleShare(String localeCode) async {
    if (_sharing) return;
    _sharing = true;
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      if (boundary.debugNeedsPaint) {
        await WidgetsBinding.instance.endOfFrame;
      }

      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final ayah = widget.ayah;
      final shareText =
          '${ayah.translationForLocale(localeCode)} (${ayah.surahNameForLocale(localeCode)} ${ayah.surahNumber}:${ayah.ayahNumber})';

      await ref.read(ayahShareServiceProvider).shareImageBytes(
            pngBytes: pngBytes,
            fileName: 'mikat_ayah_${ayah.surahNumber}_${ayah.ayahNumber}.png',
            shareText: shareText,
          );
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeColors = theme.extension<AppThemeColors>()!;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Column(
      key: const Key('home_daily_ayah_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l10n.homeDailyAyahTitle,
              style: theme.textTheme.headlineSmall,
            ),
            const Spacer(),
            TextButton(
              onPressed: () => context.go(AppRoutes.quran),
              child: Text(l10n.navQuran),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.spaceSm),
        Stack(
          children: [
            RepaintBoundary(
              key: _boundaryKey,
              child: DailyAyahShareCard(
                ayah: widget.ayah,
                localeCode: localeCode,
                readSurahAction: () => context.go(
                  AppRoutes.quranSurah(widget.ayah.surahNumber),
                ),
              ),
            ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              top: AppTokens.spaceLg,
              end: AppTokens.spaceLg,
              child: Material(
                color: themeColors.iconWell,
                shape: const CircleBorder(),
                child: IconButton(
                  key: const Key('daily_ayah_share_button'),
                  onPressed: _sharing ? null : () => _handleShare(localeCode),
                  tooltip: l10n.homeShareAyahAction,
                  icon: Icon(
                    Icons.share_outlined,
                    size: 20,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
