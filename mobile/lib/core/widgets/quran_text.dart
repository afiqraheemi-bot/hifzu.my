import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

enum QuranTextSize { ayah, preview }

/// Renders Arabic Quran text using the bundled Scheherazade New font.
///
/// The primary Quran font is registered in pubspec.yaml, so rendering does not
/// depend on Google Fonts runtime fetching, browser cache, or network access.
/// Flutter's fallback system (see [HifzuTypography.quranFontFallback]) remains
/// in place for platform-level resilience.
///
/// [QuranText.preload] is kept as a no-op compatibility hook for app startup.
class QuranText extends StatelessWidget {
  const QuranText(
    this.text, {
    this.size = QuranTextSize.ayah,
    this.color = HifzuPalette.ink,
    this.textAlign = TextAlign.right,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String text;
  final QuranTextSize size;
  final Color color;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// Compatibility hook. The Quran font is bundled locally, so this resolves
  /// immediately and performs no network work.
  static Future<List<void>> preload() => HifzuTypography.preload();

  /// Returns the [TextStyle] for the given size and color, ready to use in
  /// any widget that needs inline Quran styling.
  static TextStyle style({
    QuranTextSize size = QuranTextSize.ayah,
    Color color = HifzuPalette.ink,
  }) {
    return switch (size) {
      QuranTextSize.ayah => HifzuTypography.ayah(color: color),
      QuranTextSize.preview => HifzuTypography.ayahPreview(color: color),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = style(size: size, color: color);
    return Text(
      text,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      maxLines: maxLines,
      overflow: overflow,
      style: s,
      strutStyle: HifzuTypography.quranStrut(
        fontSize: s.fontSize!,
        height: s.height!,
      ),
      // Explicitly apply the height multiplier to the first and last line so
      // that tall superscript alif (U+0670) and maddah marks on the very
      // first line of a Text widget are never clipped against the widget top.
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      ),
    );
  }
}
