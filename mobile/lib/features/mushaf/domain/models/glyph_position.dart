import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The screen-space (or page-space) position of a single rendered glyph
/// cluster within a [MushafWord].
///
/// ## Status in prototype
/// The [PrototypeMushafRenderer] does not populate glyph positions.
/// A production HarfBuzz / canvas renderer will compute these after the
/// shaping pass and report them via [WordBoundingBox.glyphs].
///
/// ## Coordinate convention
/// [rect] is in page-relative normalised coordinates when reported by
/// the page renderer, and converted to screen-absolute coordinates by
/// [MushafPageView] before being handed to overlay layers.
@immutable
class GlyphPosition {
  const GlyphPosition({
    required this.glyphIndex,
    required this.rect,
    required this.codePoints,
  });

  /// 0-based glyph cluster index within the parent word's shaped output.
  final int glyphIndex;

  /// Bounding rectangle for this glyph cluster.
  final Rect rect;

  /// UTF-16 code units that map to this glyph cluster (may be multiple
  /// code points for ligatures or combining mark sequences).
  final String codePoints;
}
