import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';

/// HIFZU V2 Typography System
///
/// Two-typeface system. One rule: Quran text is always the typographic hero.
///
/// LATIN UI FONT: Poppins
///   — Friendly geometric sans; rounds mirror the logo.
///   — Used for all non-Arabic interface text.
///
/// ARABIC QURAN FONT: Scheherazade New
///   — Tall naskh Quran style; clear harakat; generous reading rhythm.
///   — Used exclusively for Quran verse content.
///   — Never used for transliterations or UI Arabic labels.
///   — Line height 2.0–2.1 to breathe between harakāt.
///
/// SCALE PHILOSOPHY:
///   Display (48–56px) — session milestones, full-screen result numbers.
///   Headline (24–32px) — page / section titles.
///   Title   (17–20px)  — card titles, AppBar labels.
///   Body    (13–16px)  — primary reading text.
///   Label   (11–13px)  — metadata, pills, eyebrows.
///   Caption (11px)     — timestamps, fine print.
///
///   Quran Ayah   (34px, lh 2.05) — primary recitation display.
///   Quran Preview(27px, lh 2.0)  — preview cards, Murajaah due rows.
///   Quran Header (24px, lh 1.85) — surah name in AppBar / compact areas.
abstract final class HifzuTypography {
  // ── Arabic font fallback chain ───────────────────────────────────────────
  //
  // Kept as an audit reference only. QuranText does not attach fallback fonts:
  // if the engine falls through to another Arabic font, Uthmani mark
  // positioning can differ and recreate the overlap bug we are preventing.
  static const List<String> quranFontFallback = [
    'ScheherazadeNew',
    'Scheherazade New',
    'AmiriQuran',
    'Amiri',
    'Noto Naskh Arabic',
    'Arial',
    'Times New Roman',
    'serif',
  ];

  // ── OpenType features required for correct Uthmani Arabic shaping ────────
  //
  // These are enabled by default in most text engines, but are declared
  // explicitly here to make the rendering contract auditable and to protect
  // against any future platform or engine regression.
  //
  // mark / mkmk — GPOS mark attachment and mark-to-mark attachment.
  //   Required for harakat, maddah (U+0653), superscript alif (U+0670),
  //   shadda, and any stacked combining mark to attach correctly to the
  //   base glyph rather than floating or overlapping.
  //
  // calt — contextual alternates; selects correct Uthmani glyph forms.
  // curs — cursive attachment; joins Arabic letter strokes correctly.
  // liga — standard ligatures (e.g., lam-alef).
  static const List<FontFeature> quranFontFeatures = [
    FontFeature.enable('mark'),
    FontFeature.enable('mkmk'),
    FontFeature.enable('calt'),
    FontFeature.enable('curs'),
    FontFeature.enable('liga'),
  ];

  // ── Text theme builder ───────────────────────────────────────────────────
  /// Applies Poppins to the full Material text theme.
  static TextTheme textTheme(TextTheme base, {required Color color}) {
    return GoogleFonts.poppinsTextTheme(
      base,
    ).apply(bodyColor: color, displayColor: color);
  }

  // ── Quran text styles ────────────────────────────────────────────────────
  //
  // IMPORTANT: letterSpacing MUST be 0.0 (not null) on every Quran style.
  //
  // When letterSpacing is null, Flutter's text cascade fills it from the
  // ambient DefaultTextStyle — which is the Poppins Material theme.  Poppins
  // bodyMedium carries ~0.25 sp of letter spacing (per M3 spec).  Any
  // non-zero letter spacing breaks Harfbuzz's Arabic GPOS mark-positioning
  // lookups: combining marks (harakat, maddah, superscript alif, shadda)
  // detach from their base glyphs and visually collide or stack incorrectly.
  // Explicit 0.0 prevents theme inheritance and keeps Arabic shaping intact.

  // ── Quran strut style ────────────────────────────────────────────────────
  //
  // A StrutStyle pins the minimum line height independently of the font
  // metrics returned by the OS font engine, which can vary across platforms.
  // forceStrutHeight: true makes this the authoritative value — the same
  // height is guaranteed on Android, iOS, and Web regardless of what
  // the shaping engine reports for Scheherazade New's ascent/descent boxes.
  // This eliminates the class of bug where a line with only a single
  // superscript alif or maddah character renders at a collapsed height.
  static StrutStyle quranStrut({
    required double fontSize,
    required double height,
  }) {
    return StrutStyle(
      fontFamily: 'ScheherazadeNew',
      fontSize: fontSize,
      height: height,
      leading: 0,
      forceStrutHeight: true,
    );
  }

  /// 34px · lh 2.05 · ls 0 · ws 0 · Scheherazade New
  /// Primary recitation text — Hafazan, Murajaah session cards.
  /// Never place on a coloured or gradient background.
  static TextStyle ayah({Color color = HifzuPalette.ink, double size = 34}) {
    return TextStyle(
      fontFamily: 'ScheherazadeNew',
      color: color,
      fontSize: size,
      height: 2.05,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.0,
      wordSpacing: 0.0,
      fontFeatures: quranFontFeatures,
    );
  }

  /// 27px · lh 2.0 · ls 0 · ws 0 · Scheherazade New
  /// Preview contexts — due-queue rows, live recitation context cards, bank list.
  static TextStyle ayahPreview({Color color = HifzuPalette.ink}) {
    return TextStyle(
      fontFamily: 'ScheherazadeNew',
      color: color,
      fontSize: 27,
      height: 2.0,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.0,
      wordSpacing: 0.0,
      fontFeatures: quranFontFeatures,
    );
  }

  /// 24px · lh 1.85 · ls 0 · ws 0 · Scheherazade New
  /// Surah Arabic name in AppBar or compact header tiles.
  /// lh stays generous: tight values clip stacked Uthmani marks.
  static TextStyle surahTitle({Color color = HifzuPalette.ink}) {
    return TextStyle(
      fontFamily: 'ScheherazadeNew',
      color: color,
      fontSize: 24,
      fontWeight: FontWeight.w400,
      height: 1.85,
      letterSpacing: 0.0,
      wordSpacing: 0.0,
      fontFeatures: quranFontFeatures,
    );
  }

  /// 22px · lh 1.95 · ls 0 · ws 0 · Scheherazade New
  /// Basmala, short Quranic phrases embedded in UI cards.
  /// lh stays generous: tight values clip stacked Uthmani marks.
  static TextStyle ayahInline({Color color = HifzuPalette.ink}) {
    return TextStyle(
      fontFamily: 'ScheherazadeNew',
      color: color,
      fontSize: 22,
      height: 1.95,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.0,
      wordSpacing: 0.0,
      fontFeatures: quranFontFeatures,
    );
  }

  // ── Display — milestone moments ──────────────────────────────────────────

  /// 56px · w800 · lh 1.0
  /// Score number, session completion hero number.
  /// Appears once per screen, maximum.
  static const TextStyle displayHero = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.5,
    height: 1.0,
    color: HifzuPalette.ink,
  );

  /// 40px · w800 · lh 1.1
  /// Section result metric ("100%" in result screen).
  static const TextStyle displayMetric = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    height: 1.1,
    color: HifzuPalette.ink,
  );

  // ── Headline ─────────────────────────────────────────────────────────────

  /// 28px · w800 · lh 1.2 · ls -0.5
  /// Page titles, onboarding headings, celebratory screens.
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
    color: HifzuPalette.ink,
  );

  /// 24px · w800 · lh 1.25
  /// Section headings, dialog titles.
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.25,
    color: HifzuPalette.ink,
  );

  // ── Title ────────────────────────────────────────────────────────────────

  /// 20px · w800 · lh 1.3
  /// AppBar title, bottom-sheet title, card section title.
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.3,
    color: HifzuPalette.ink,
  );

  /// 17px · w700 · lh 1.35
  /// Card primary line, list tile title, sub-section label.
  static const TextStyle titleMedium = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.35,
    color: HifzuPalette.ink,
  );

  /// 15px · w700 · lh 1.4
  /// Button labels, tab labels, chip labels.
  static const TextStyle titleSmall = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.4,
    color: HifzuPalette.ink,
  );

  // ── Body ─────────────────────────────────────────────────────────────────

  /// 16px · w400 · lh 1.6
  /// Primary reading paragraphs, descriptions.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: HifzuPalette.ink,
  );

  /// 14px · w400 · lh 1.55
  /// Default body text — list subtitles, card body, modal text.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: HifzuPalette.ink,
  );

  /// 13px · w400 · lh 1.5
  /// Secondary body — supporting detail, helper text under inputs.
  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: HifzuPalette.muted,
  );

  // ── Label ────────────────────────────────────────────────────────────────

  /// 13px · w700 · lh 1.3
  /// Status pills, nav labels (active), section count badges.
  static const TextStyle labelLarge = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: HifzuPalette.ink,
  );

  /// 12px · w600 · lh 1.3
  /// Divider labels ("Tanda manual"), metadata rows, input field labels.
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: HifzuPalette.muted,
  );

  // ── Eyebrow / Caption ────────────────────────────────────────────────────

  /// 12px · w700 · ls 0.4
  /// All-caps-feel section eyebrows (not actually uppercased by convention —
  /// weight does the work). Stat labels, result subsections.
  static const TextStyle eyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: HifzuPalette.muted,
  );

  /// 11px · w400 · lh 1.4
  /// Timestamps, fine print, legal-type disclaimers inside cards.
  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: HifzuPalette.muted,
  );

  // ── Semantic shortcuts ────────────────────────────────────────────────────

  /// Navigation tab label — 11px matched to NavigationBarTheme.
  static const TextStyle navLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1,
    color: HifzuPalette.muted,
  );

  /// Navigation tab label (selected state).
  static const TextStyle navLabelSelected = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1,
    color: HifzuPalette.deepPurple,
  );

  // ── Font preloading ──────────────────────────────────────────────────────
  /// Quran font is bundled locally, so there is no async font fetch to warm.
  /// Kept for startup compatibility with [QuranText.preload].
  static Future<List<void>> preload() async => const [];
}
