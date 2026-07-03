import 'package:flutter/material.dart';

/// HIFZU V2 Design System — Color Tokens
///
/// PRIMARY BRAND: #6C4CF1 (Purple) — wisdom, premium, tradition reinterpreted.
/// ACCENT:        #2DD4BF (Teal)   — the dot above the HIFZU wordmark; reserved.
/// BACKGROUND:    #FAF8F5 (Cream)  — warm parchment; Mushaf-like reading ground.
///
/// SURFACE HIERARCHY (light, 5 levels):
///   cream       — scaffold background (Level 0)
///   surfaceAlt  — slightly elevated containers, input fills (Level 1)
///   surface     — cards, sheets, dialogs (Level 2)
///   lavender    — mid-tone dividers and tinted accents (Level 3)
///   softPurple  — pill backgrounds, selected state fills (Level 4)
///
/// COLOR USAGE RULES:
///   1. Never place Quran text on purple, teal, or any gradient background.
///      Quran text lives on surface (white), cream, or surfaceAlt only.
///   2. Gold is reserved for rare premium accents.
///      Do not use gold for status, navigation, or gamified rewards.
///   3. Teal is reserved for live/recording indicators and Tarteel mode.
///      Do not use teal for generic CTAs.
///   4. Danger (red) is error and destructive-action only — never
///      synonymous with "wrong Quran pronunciation" to avoid distressing
///      children. Use warning (amber) for "needs improvement" states.
///
abstract final class HifzuPalette {
  // ── Brand core ───────────────────────────────────────────────────────────
  static const purple = Color(0xFF6C4CF1); // primary — CTA, progress, brand
  static const deepPurple = Color(0xFF4A36D8); // nav active, heading accent
  static const softPurple = Color(0xFFF4F1FF); // pill background, selected fill
  static const lavender = Color(0xFFE4DBFF); // mid-tone dividers, tinted cards
  static const cream = Color(0xFFFAF8F5); // scaffold background (Level 0)
  static const ink = Color(0xFF241F4B); // primary text
  static const muted = Color(0xFF7E7897); // secondary / caption text
  static const mint = Color(0xFFBEEAD8); // soft accent surface (reserved)

  /// Teal accent — the dot above the HIFZU wordmark.
  /// Reserved for: recording indicator, Tarteel-mode correct feedback.
  /// Do NOT use for generic primary CTAs.
  static const teal = Color(0xFF2DD4BF);

  // ── Premium accent ───────────────────────────────────────────────────────
  /// Gold — rare premium accent.
  /// Inspired by illuminated manuscript gold leaf.
  static const gold = Color(0xFFD97706); // primary gold
  static const goldSoft = Color(
    0xFFFEF3C7,
  ); // gold soft surface (same as warningSoft)
  static const goldBright = Color(0xFFF59E0B); // bright variant for star icons

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const success = Color(0xFF22C55E);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const info = Color(0xFF3B82F6);
  static const infoSoft = Color(0xFFEFF6FF);

  // ── Neutral surfaces (light) ──────────────────────────────────────────────
  static const surface = Colors.white; // cards, sheets (Level 2)
  static const surfaceAlt = Color(
    0xFFF8F6FC,
  ); // input fills, alt containers (Level 1)
  static const border = Color(0xFFEAE5F5); // card/input border

  // ── Elevation shadows ────────────────────────────────────────────────────
  /// Level 1 card shadow — ambient, barely perceptible.
  static const List<BoxShadow> shadowCard = [
    BoxShadow(color: Color(0x0A49359A), blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// Level 2 hero shadow — elevated action card, primary CTA card.
  static const List<BoxShadow> shadowHero = [
    BoxShadow(color: Color(0x1F7257D8), blurRadius: 24, offset: Offset(0, 10)),
  ];

  /// Level 3 sheet shadow — modal bottom sheet catch-light.
  static const List<BoxShadow> shadowSheet = [
    BoxShadow(color: Color(0x1A241F4B), blurRadius: 40, offset: Offset(0, -4)),
  ];

  /// Level 3 dialog shadow — alert dialogs, pickers.
  static const List<BoxShadow> shadowDialog = [
    BoxShadow(color: Color(0x26241F4B), blurRadius: 48, offset: Offset(0, 16)),
  ];

  // ── Tarteel mode ──────────────────────────────────────────────────────────
  static const tarteelCorrect = Color(0xFF22C55E); // word matched — green
  static const tarteelSkipped = Color(0xFFF59E0B); // lookahead skip — amber
  static const tarteelStuck = Color(0xFFEF4444);   // mismatch — reserved for errors only
  static const tarteelPending = Color(0xFF7E7897); // not yet reached

  // ── Dark theme tokens (defined, not yet activated) ────────────────────────
  static const darkBackground = Color(0xFF1B1730);
  static const darkSurface = Color(0xFF241F3D);
  static const darkSurfaceAlt = Color(0xFF2E2750);
  static const darkBorder = Color(0xFF3B335C);
  static const darkInk = Color(0xFFF4F1FB);
  static const darkMuted = Color(0xFFB6AFD0);
  static const darkPrimary = Color(0xFF9C8CF5);
  static const darkGold = Color(0xFFFBBF24);
}
