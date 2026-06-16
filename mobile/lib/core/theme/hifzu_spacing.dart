/// HIFZU spacing & radius scale — a 4px grid used for consistent padding,
/// gaps, and corner radii across restyled screens.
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
  static const lg = 20.0;
  static const xl = 28.0;

  /// Fully rounded — used for pills/badges.
  static const pill = 999.0;
}
