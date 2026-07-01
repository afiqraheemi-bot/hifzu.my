import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/glyph_position.dart';

/// Screen-space bounding box of a single rendered [MushafWord].
///
/// [MushafRenderer] implementations report a [WordBoundingBox] for every
/// word on the page after the layout phase.  Overlay layers (tajwid colour,
/// AI feedback highlight, gesture target, word-by-word audio sync) consume
/// these boxes to position themselves without touching the renderer core.
///
/// ## Coordinate system
/// [rect] is in screen (global) coordinates as returned by
/// `RenderObject.localToGlobal`.  Overlay widgets placed inside the same
/// [Stack] as the renderer can use these directly for [Positioned] placement.
///
/// ## Prototype limitation
/// [PrototypeMushafRenderer] reports an empty list — no bounding boxes are
/// measured.  Overlays receive empty boxes and should degrade gracefully.
@immutable
class WordBoundingBox {
  const WordBoundingBox({
    required this.surahNumber,
    required this.ayahNumber,
    required this.wordIndex,
    required this.rect,
    this.glyphs = const [],
  });

  final int surahNumber;
  final int ayahNumber;

  /// 1-based word position within the ayah — matches [MushafWord.wordIndex].
  final int wordIndex;

  /// Screen-space bounding rectangle for this word.
  final Rect rect;

  /// Optional per-glyph positions within this word.
  /// Empty on the prototype renderer; populated by production HarfBuzz renderer.
  final List<GlyphPosition> glyphs;
}
