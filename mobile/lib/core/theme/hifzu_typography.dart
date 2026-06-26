import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';

/// HIFZU typography tokens.
///
/// - UI text uses Poppins (already the app default via [GoogleFonts]).
/// - Quran ayah text uses Amiri Quran, a Uthmani-script Arabic typeface,
///   so recitation text is always the most visually prominent element on
///   Hafazan/Murajaah screens.
abstract final class HifzuTypography {
  static const List<String> quranFontFallback = [
    'Amiri',
    'Scheherazade New',
    'Noto Naskh Arabic',
    'Arial',
    'Times New Roman',
    'serif',
  ];

  /// Builds the full Material text theme for [base], applying Poppins and
  /// HIFZU's ink/muted text colors.
  static TextTheme textTheme(TextTheme base, {required Color color}) {
    return GoogleFonts.poppinsTextTheme(
      base,
    ).apply(bodyColor: color, displayColor: color);
  }

  /// Style for large Quran ayah text (Hafazan/Murajaah recitation cards).
  static TextStyle ayah({Color color = HifzuPalette.ink, double size = 30}) {
    return GoogleFonts.amiriQuran(
      color: color,
      fontSize: size,
      height: 2.05,
      fontWeight: FontWeight.w400,
    ).copyWith(fontFamilyFallback: quranFontFallback);
  }

  /// Smaller Quran text style — used for due-queue preview snippets.
  static TextStyle ayahPreview({Color color = HifzuPalette.ink}) {
    return GoogleFonts.amiriQuran(
      color: color,
      fontSize: 23,
      height: 2,
    ).copyWith(fontFamilyFallback: quranFontFallback);
  }

  /// Small all-caps-style label used for section headers and stat labels.
  static const TextStyle eyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: HifzuPalette.muted,
  );
}
