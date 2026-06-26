import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';

enum QuranTextSize { ayah, preview }

/// Renders Arabic Quran text using Amiri Quran with graceful fallback.
///
/// Google Fonts loads Amiri Quran asynchronously on first use.  Flutter's
/// font-fallback system (see [HifzuTypography.quranFontFallback]) renders the
/// text with a system Arabic/serif font immediately, then automatically
/// re-renders once Amiri Quran is cached — no square-box glyphs, no manual
/// future-waiting needed.
///
/// Call [QuranText.preload] at app startup to warm the font cache before the
/// first Quran page opens, giving the smoothest possible experience.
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

  /// Warms the Google Fonts cache for both Quran text styles.
  /// Call once from [main] / app initialisation before the first Quran page.
  static Future<List<void>> preload() => GoogleFonts.pendingFonts([
    HifzuTypography.ayah(),
    HifzuTypography.ayahPreview(),
  ]);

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
    return Text(
      text,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      maxLines: maxLines,
      overflow: overflow,
      style: style(size: size, color: color),
    );
  }
}
