import 'package:flutter/material.dart';

/// HIFZU design-system color tokens — aligned with the v2 design spec.
///
/// Primary: #6C4CF1 · Soft Lavender: #F4F1FF · Accent Mint: #2DD4BF
/// Background: #FAF8F5 · Text Primary: #241F4B · Text Secondary: #7E7897
abstract final class HifzuPalette {
  // ── Brand core ────────────────────────────────────────────────────────────
  static const purple = Color(0xFF6C4CF1);      // primary — spec #6C4CF1
  static const deepPurple = Color(0xFF4A36D8);  // darker variant, nav/headings
  static const softPurple = Color(0xFFF4F1FF);  // soft lavender — spec #F4F1FF
  static const lavender = Color(0xFFE4DBFF);    // mid-tone lavender dividers
  static const cream = Color(0xFFFAF8F5);       // background — spec #FAF8F5
  static const ink = Color(0xFF241F4B);         // text primary — spec #241F4B
  static const muted = Color(0xFF7E7897);       // text secondary — spec #7E7897
  static const mint = Color(0xFFBEEAD8);        // soft mint surface

  /// Saturated teal accent — spec: #2DD4BF.
  static const teal = Color(0xFF2DD4BF);

  // ── Semantic ─────────────────────────────────────────────────────────────
  static const success = Color(0xFF22C55E);     // spec #22C55E
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);     // spec #F59E0B
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFEF4444);      // spec #EF4444
  static const dangerSoft = Color(0xFFFEE2E2);

  /// Phase 3 Tarteel mode reserved tokens.
  static const tarteelStuck = Color(0xFFEF4444);
  static const tarteelCorrect = Color(0xFF22C55E);

  // ── Neutral surfaces (light) ──────────────────────────────────────────────
  static const surface = Colors.white;          // spec #FFFFFF cards
  static const surfaceAlt = Color(0xFFF8F6FC);
  static const border = Color(0xFFEAE5F5);      // spec #EAE5F5

  // ── Dark theme tokens (defined, not yet activated) ────────────────────────
  static const darkBackground = Color(0xFF1B1730);
  static const darkSurface = Color(0xFF241F3D);
  static const darkSurfaceAlt = Color(0xFF2E2750);
  static const darkBorder = Color(0xFF3B335C);
  static const darkInk = Color(0xFFF4F1FB);
  static const darkMuted = Color(0xFFB6AFD0);
  static const darkPrimary = Color(0xFF9C8CF5);
}
