import 'package:flutter/material.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/word_bounding_box.dart';
import 'package:hifzu_mobile/features/mushaf/domain/renderer/mushaf_renderer.dart';

/// Composable Mushaf page widget.
///
/// ## Composition model
///
/// ```
/// MushafPageView
/// └── Stack
///     ├── [renderer.buildPage]          ← core rendering (Amiri Quran text)
///     ├── overlay[priority=0]           ← e.g. TajwidColourOverlay
///     ├── overlay[priority=10]          ← e.g. AiFeedbackOverlay
///     ├── overlay[priority=20]          ← e.g. GestureLayer
///     └── overlay[priority=30]          ← e.g. ZoomLoupe
/// ```
///
/// ## Adding a future overlay
/// ```dart
/// MushafPageView(
///   page: page,
///   renderer: const PrototypeMushafRenderer(),
///   overlays: [
///     WordHighlightOverlay(wordKey: ('1', 5, 2)),
///     TajwidColourOverlay(),
///   ],
/// )
/// ```
///
/// ## Bounding box lifecycle
/// 1. [MushafPageView] calls [MushafRenderer.buildPage] with an
///    [onBoundingBoxesResolved] callback.
/// 2. The renderer fires the callback after its layout phase with a
///    [List<WordBoundingBox>] covering every word on the page.
/// 3. [MushafPageView] stores the boxes and passes them to every [MushafOverlay]
///    on the next build.  Overlays use boxes to position [Positioned] children.
/// 4. Prototype renderer fires with an empty list — overlays must degrade gracefully.
class MushafPageView extends StatefulWidget {
  const MushafPageView({
    required this.page,
    required this.renderer,
    this.config = const MushafRenderConfig(),
    this.overlays = const [],
    super.key,
  });

  final MushafPage page;
  final MushafRenderer renderer;
  final MushafRenderConfig config;

  /// Overlay layers rendered on top of the core renderer, sorted by
  /// [MushafOverlay.priority] (ascending — lowest renders first).
  final List<MushafOverlay> overlays;

  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  List<WordBoundingBox> _boundingBoxes = const [];

  void _onBoundingBoxesResolved(List<WordBoundingBox> boxes) {
    if (mounted) {
      setState(() => _boundingBoxes = boxes);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort overlays by priority each build so consumer can mutate the list
    // between builds without breaking ordering.
    final sortedOverlays = [...widget.overlays]
      ..sort((a, b) => a.priority.compareTo(b.priority));

    return Stack(
      children: [
        widget.renderer.buildPage(
          context: context,
          page: widget.page,
          config: widget.config,
          onBoundingBoxesResolved: _onBoundingBoxesResolved,
        ),
        for (final overlay in sortedOverlays)
          overlay.build(context, _boundingBoxes),
      ],
    );
  }
}
