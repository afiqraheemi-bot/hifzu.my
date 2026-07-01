import 'package:flutter/foundation.dart';

/// Classifies a line for visual treatment during rendering.
///
/// The renderer switches layout and style per type; consumer overlays
/// (e.g. tajwid colour, AI highlight) read this to decide whether a
/// line is eligible for word-level annotation.
enum MushafLineType {
  /// The Basmala — centred, decorative, not counted as a numbered verse
  /// on non-Fatihah pages.
  basmala,

  /// A centred surah-name divider (e.g. سُورَةُ ٱلإِخۡلَاص).
  /// Words in this line type carry surahNumber only; ayahNumber is 0.
  surahHeader,

  /// A normal verse line (first line of an ayah, or a short ayah).
  verse,

  /// Continuation of a verse that began on a previous line.
  continuedVerse,
}

/// One space-delimited Arabic word token from a Mushaf page.
///
/// Word boundaries follow Unicode space characters in the Uthmani text.
/// A production renderer will enrich this with glyph-level metrics;
/// the prototype carries only the Unicode text and logical coordinates.
@immutable
class MushafWord {
  const MushafWord({
    required this.text,
    required this.surahNumber,
    required this.ayahNumber,
    required this.wordIndex,
  });

  /// Uthmani Arabic text for this word token.  Never modify.
  final String text;

  /// 1-based surah number (Quran ordering, 1–114).
  final int surahNumber;

  /// 1-based ayah number within the surah.
  /// Use 0 as a sentinel for non-verse lines (surahHeader).
  final int ayahNumber;

  /// 1-based position of this word within its ayah.
  final int wordIndex;
}

/// One typeset line on a Mushaf page.
///
/// A line may contain words from a single ayah (most common) or span
/// an ayah boundary when a verse ends mid-line.  The [type] drives both
/// visual rendering and which overlay layers apply.
@immutable
class MushafLine {
  const MushafLine({
    required this.lineIndex,
    required this.words,
    this.type = MushafLineType.verse,
  });

  /// 0-based position of this line on the page (top = 0).
  final int lineIndex;

  /// Ordered word tokens for this line (logical order, RTL display).
  final List<MushafWord> words;

  final MushafLineType type;

  /// Full Arabic text of this line: words joined by a single space.
  /// The [Text] widget with [TextDirection.rtl] handles visual ordering.
  String get text => words.map((w) => w.text).join(' ');
}

/// A single page of the Mushaf.
///
/// ## Coordinate system
/// The prototype uses a simplified line-based model.  A production
/// implementation will add page-relative normalised coordinates (origin
/// top-left, x ∈ [0,1], y ∈ [0,1]) to each word and glyph so that
/// overlay layers can position highlights without knowing screen metrics.
///
/// ## Overlay attachment
/// Layers attach to the page via [WordBoundingBox] values reported by
/// the renderer after layout.  The page model itself is layout-agnostic.
@immutable
class MushafPage {
  const MushafPage({
    required this.pageNumber,
    required this.juzNumber,
    required this.lines,
  });

  /// Page number in the standard Hafs an Asim 604-page Mushaf.
  final int pageNumber;

  /// Juz number (1–30).
  final int juzNumber;

  /// All lines on this page, in top-to-bottom order.
  final List<MushafLine> lines;

  int get lineCount => lines.length;
}
