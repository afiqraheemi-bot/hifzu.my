/// HIFZU spacing & radius scale — 8pt grid per design spec.
///
/// Spacing: 4 / 8 / 12 / 16 / 20 / 24 / 32
/// Card radius: 24 · Button radius: 20 · Nav pill: 28
abstract final class HifzuSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

abstract final class HifzuRadii {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;    // primary buttons — spec: 20px
  static const xl = 24.0;    // cards — spec: 24px
  static const xxl = 28.0;   // bottom nav pill — spec: 28px
  static const pill = 999.0; // fully rounded pills/badges
}
