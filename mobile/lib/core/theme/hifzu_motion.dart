import 'package:flutter/material.dart';

/// HIFZU V2 Motion System
///
/// Principle: sacred content enters with reverence (slow fade), UI responds
/// with immediacy (fast), completion moments breathe (gentle spring).
///
/// Three axes govern every animation decision:
///   1. Duration  — how long
///   2. Curve     — how it moves
///   3. Intent    — what it communicates
abstract final class HifzuMotion {
  // ── Duration tokens ─────────────────────────────────────────────────────
  /// 80ms — state flicker (checkbox, toggle, icon swap). No perceptual delay.
  static const instant = Duration(milliseconds: 80);

  /// 150ms — micro-feedback (button press ripple, chip select).
  static const micro = Duration(milliseconds: 150);

  /// 200ms — fast UI transitions (tab switch, inline expand/collapse).
  static const quick = Duration(milliseconds: 200);

  /// 300ms — standard cross-screen or card transitions.
  static const standard = Duration(milliseconds: 300);

  /// 400ms — deliberate reveals (bottom sheet, result card appear).
  static const gentle = Duration(milliseconds: 400);

  /// 550ms — ayah text appearance, hero section entrances.
  static const reverent = Duration(milliseconds: 550);

  /// 700ms — full-page transitions, session start ceremony.
  static const ceremony = Duration(milliseconds: 700);

  // ── Easing curves ────────────────────────────────────────────────────────
  /// Standard — elements that start and end on screen (reposition, resize).
  static const standardEasing = Curves.easeInOut;

  /// Decelerate — elements entering the screen (bottom sheets, cards
  /// appearing from below). Start fast, arrive gently.
  static const enter = Curves.easeOutCubic;

  /// Accelerate — elements leaving the screen. Start slow, exit decisively.
  static const exit = Curves.easeInCubic;

  /// Emphasised decelerate — for high-attention moments (result reveal,
  /// XP award, session completion badge).
  static const emphasised = Curves.easeOutExpo;

  /// Spring — for physical/reward interactions (XP counter, star burst).
  static const spring = Curves.elasticOut;

  /// Linear — progress bars and timers that should not ease.
  static const linear = Curves.linear;

  // ── Fade transitions ─────────────────────────────────────────────────────
  /// Ayah text fade: opacity 0→1, used whenever Quran text first appears.
  /// 550ms, easeOutCubic — mirrors the pace of turning a Mushaf page.
  static const ayahFadeDuration = reverent;
  static const ayahFadeCurve = enter;

  /// Result reveal fade: score card entering after AI assessment.
  static const resultRevealDuration = gentle;
  static const resultRevealCurve = emphasised;

  /// General content fade for AsyncValue data transitions.
  static const contentFadeDuration = quick;
  static const contentFadeCurve = enter;

  // ── Slide transitions ────────────────────────────────────────────────────
  /// Bottom-sheet slide offset — 24px below resting position.
  static const sheetSlideOffset = Offset(0, 0.08);
  static const sheetSlideDuration = gentle;
  static const sheetSlideCurve = enter;

  // ── Scale transitions ─────────────────────────────────────────────────────
  /// Achievement badge pop — scale 0.6→1.05→1.0.
  static const badgeScaleDuration = gentle;
  static const badgeScaleCurve = spring;

  // ── Pulse animation ──────────────────────────────────────────────────────
  /// Recording pulse: 900ms reverse-repeat opacity tween.
  static const pulseControllerDuration = Duration(milliseconds: 900);
  static const pulseBegin = 0.45;
  static const pulseEnd = 1.0;
  static const pulseCurve = Curves.easeInOut;

  // ── Page transitions ──────────────────────────────────────────────────────
  /// Forward navigation: new page slides in from right + fades.
  static const pageForwardDuration = standard;
  static const pageForwardCurve = enter;

  /// Back navigation: page slides out to right + fades (faster than forward).
  static const pageBackDuration = quick;
  static const pageBackCurve = exit;

  // ── AnimatedSwitcher defaults ─────────────────────────────────────────────
  /// Used in Hafazan/Murajaah to swap between ayah text and hint text.
  static const switcherDuration = Duration(milliseconds: 180);
}

/// Pre-built [PageTransitionsBuilder] that pairs with [HifzuMotion] values.
/// Register in [ThemeData.pageTransitionsTheme] to enforce the system-wide
/// navigation animation across all routes.
class HifzuPageTransitionBuilder extends PageTransitionsBuilder {
  const HifzuPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: HifzuMotion.enter,
        reverseCurve: HifzuMotion.exit,
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: HifzuMotion.enter),
        ),
        child: child,
      ),
    );
  }
}
