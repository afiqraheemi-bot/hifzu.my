import 'package:flutter/material.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/word_bounding_box.dart';

/// Immutable visual configuration passed to [MushafRenderer.buildPage].
///
/// Callers create a config and pass it through [MushafPageView]; the
/// renderer is stateless and must not cache configuration across builds.
@immutable
class MushafRenderConfig {
  const MushafRenderConfig({
    this.fontSize = 22.0,
    this.lineHeight = 2.1,
    this.horizontalPadding = 24.0,
    this.verticalPadding = 32.0,
    this.backgroundColor = const Color(0xFFFAF8F5), // HifzuPalette.cream
    this.textColor = const Color(0xFF241F4B),         // HifzuPalette.ink
    this.interlineSpacing = 0.0,
  });

  /// Font size in logical pixels for verse text.
  final double fontSize;

  /// Line-height multiplier applied to [fontSize].
  final double lineHeight;

  /// Horizontal padding inside the page container.
  final double horizontalPadding;

  /// Vertical padding inside the page container.
  final double verticalPadding;

  final Color backgroundColor;
  final Color textColor;

  /// Extra vertical gap between adjacent lines, beyond what [lineHeight]
  /// already provides.  Use 0 for a traditional compact Mushaf layout.
  final double interlineSpacing;
}

/// Abstract renderer contract.
///
/// ## Pluggability
/// The prototype ships [PrototypeMushafRenderer].  Future implementations
/// can swap in:
///   - A GPU canvas renderer with precise Uthmani glyph positions
///   - A PDF-backed renderer for offline Mushaf packages
///   - A server-side pre-rasterised tile renderer
///
/// None of the above require changes to [MushafPageView], overlay layers,
/// or any consumer widget — only a different [MushafRenderer] instance is
/// passed in.
///
/// ## Bounding-box contract
/// Implementations MUST call [onBoundingBoxesResolved] (when non-null) after
/// the layout phase, even if the list is empty.  The callback is fired at
/// most once per [buildPage] call.  Overlay layers depend on receiving the
/// callback to know that layout is complete.
abstract class MushafRenderer {
  const MushafRenderer();

  /// Human-readable identifier shown in debug UIs and analytics.
  String get rendererName;

  /// Build the widget tree for a single [page].
  ///
  /// The returned widget must fit within its parent's constraints.
  /// [onBoundingBoxesResolved] is called (post-frame) with screen-space
  /// [WordBoundingBox] values for every rendered word.
  Widget buildPage({
    required BuildContext context,
    required MushafPage page,
    required MushafRenderConfig config,
    ValueChanged<List<WordBoundingBox>>? onBoundingBoxesResolved,
  });
}

/// Contract for layers that stack on top of the core renderer.
///
/// ## Composability
/// [MushafPageView] collects overlays from its consumer, sorts them by
/// [priority], and places them as [Stack] children above the renderer
/// output.  Overlays never modify renderer state.
///
/// ## Future implementations
/// ```
/// class TajwidColourOverlay extends MushafOverlay { ... }
/// class AiFeedbackOverlay  extends MushafOverlay { ... }
/// class WordHighlightOverlay extends MushafOverlay { ... }
/// class GestureLayer       extends MushafOverlay { ... }
/// class ZoomLayer          extends MushafOverlay { ... }
/// ```
///
/// Each overlay receives [WordBoundingBox] values resolved by the renderer
/// and can use [Positioned] / [CustomPaint] to draw without coupling to
/// the renderer internals.
abstract class MushafOverlay {
  const MushafOverlay();

  /// Build the overlay widget.
  ///
  /// [boundingBoxes] contains screen-space word positions reported by the
  /// renderer.  Empty on the prototype; overlays should handle empty boxes
  /// gracefully (e.g. by rendering nothing).
  Widget build(BuildContext context, List<WordBoundingBox> boundingBoxes);

  /// Stacking order.  Lower values render closer to the page surface.
  /// Suggested scale:
  ///   0–9   : colour washes (tajwid, theme)
  ///   10–19 : word highlights (AI feedback, selection)
  ///   20–29 : gesture capture layers
  ///   30–39 : floating UI (zoom loupe, tooltip)
  int get priority => 0;
}
