import 'package:flutter/material.dart';

/// HIFZU brand color tokens, extracted from the HIFZU logo (`hifzu —
/// Memorize Better.`) and extended with the semantic colors needed across
/// Dashboard, Hafazan, and Murajaah.
///
/// [light] is the palette currently used throughout the app.
/// [dark] is provided so the app is "dark mode ready" per the design
/// system, but is not wired up as the active theme yet.
abstract final class HifzuPalette {
  // Brand core
  static const purple = Color(0xFF7257D8);
  static const deepPurple = Color(0xFF49359A);
  static const softPurple = Color(0xFFF1EDFF);
  static const lavender = Color(0xFFE3DAFF);
  static const cream = Color(0xFFFFFBF5);
  static const ink = Color(0xFF2A2540);
  static const muted = Color(0xFF746F86);
  static const mint = Color(0xFFBEEAD8);

  /// Saturated teal accent, sampled from the dot above the HIFZU wordmark.
  /// Used sparingly for highlights, "live"/active indicators, and the
  /// Tarteel-mode "correct word" state.
  static const teal = Color(0xFF21D6C0);

  // Semantic colors for review/status states (Murajaah due/overdue, etc.)
  static const success = Color(0xFF34A871);
  static const successSoft = Color(0xFFE2F6EC);
  static const warning = Color(0xFFE8932E);
  static const warningSoft = Color(0xFFFCEEDB);
  static const danger = Color(0xFFD9536F);
  static const dangerSoft = Color(0xFFFCE7EC);

  /// Reserved for AI Recitation Tracking Phase 3 ("Tarteel Mode") — the
  /// "stuck / mismatch" highlight color. Not used by any shipped screen
  /// yet; reserved here so the token exists before that feature lands.
  static const tarteelStuck = Color(0xFFE4536C);

  /// Reserved for Phase 3 — the "word matched / correct" reveal color.
  static const tarteelCorrect = Color(0xFF2FBE8F);

  // Neutral surfaces (light theme)
  static const surface = Colors.white;
  static const surfaceAlt = Color(0xFFF8F6FC);
  static const border = Color(0xFFE7E0F7);

  // Dark theme tokens — defined for future activation, not yet wired into
  // the active ThemeData.
  static const darkBackground = Color(0xFF1B1730);
  static const darkSurface = Color(0xFF241F3D);
  static const darkSurfaceAlt = Color(0xFF2E2750);
  static const darkBorder = Color(0xFF3B335C);
  static const darkInk = Color(0xFFF4F1FB);
  static const darkMuted = Color(0xFFB6AFD0);
  static const darkPrimary = Color(0xFF9C8CF5);
}
