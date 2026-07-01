import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/word_bounding_box.dart';
import 'package:hifzu_mobile/features/mushaf/domain/renderer/mushaf_renderer.dart';

/// Phase 1 prototype renderer — renders one [MushafPage] as a linear
/// column of [Text] widgets using the Amiri Quran font.
///
/// ## What this renderer does
/// - Renders each [MushafLine] as a single RTL [Text] widget
/// - Applies Amiri Quran font with the same OpenType feature set as
///   the production [QuranText] widget (mark, mkmk, calt, curs, liga)
/// - Honours [MushafRenderConfig] font size, padding and colours
/// - Differentiates basmala, surah headers and verse lines visually
///
/// ## What it deliberately does NOT do
/// - No glyph-level word position measurement (bounding boxes are empty)
/// - No page-accurate line-break reflow
/// - No zoom, gesture, or overlay wiring (handled by [MushafPageView])
///
/// ## Upgrade path
/// Replace with a [CustomPainter]-based renderer or a Canvas-rasterised
/// renderer that calls [onBoundingBoxesResolved] with real [WordBoundingBox]
/// values.  [MushafPageView] and all overlay layers require no changes.
class PrototypeMushafRenderer extends MushafRenderer {
  const PrototypeMushafRenderer();

  @override
  String get rendererName => 'PrototypeMushafRenderer v0.1';

  @override
  Widget buildPage({
    required BuildContext context,
    required MushafPage page,
    required MushafRenderConfig config,
    ValueChanged<List<WordBoundingBox>>? onBoundingBoxesResolved,
  }) {
    return _PrototypePageContent(
      page: page,
      config: config,
      onBoundingBoxesResolved: onBoundingBoxesResolved,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PrototypePageContent extends StatefulWidget {
  const _PrototypePageContent({
    required this.page,
    required this.config,
    this.onBoundingBoxesResolved,
  });

  final MushafPage page;
  final MushafRenderConfig config;
  final ValueChanged<List<WordBoundingBox>>? onBoundingBoxesResolved;

  @override
  State<_PrototypePageContent> createState() => _PrototypePageContentState();
}

class _PrototypePageContentState extends State<_PrototypePageContent> {
  @override
  void initState() {
    super.initState();
    // Prototype limitation: bounding boxes are not measured.
    // The callback is still called (with an empty list) so that MushafPageView
    // and overlay layers know that layout is complete.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onBoundingBoxesResolved?.call(const []);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.config.backgroundColor,
      padding: EdgeInsets.symmetric(
        horizontal: widget.config.horizontalPadding,
        vertical: widget.config.verticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final line in widget.page.lines) ...[
            _buildLine(line),
            if (widget.config.interlineSpacing > 0)
              SizedBox(height: widget.config.interlineSpacing),
          ],
        ],
      ),
    );
  }

  Widget _buildLine(MushafLine line) {
    return switch (line.type) {
      MushafLineType.basmala       => _BasmalaLine(line: line, config: widget.config),
      MushafLineType.surahHeader   => _SurahHeaderLine(line: line, config: widget.config),
      MushafLineType.verse         => _VerseLine(line: line, config: widget.config),
      MushafLineType.continuedVerse => _VerseLine(line: line, config: widget.config),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Line type widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Shared Amiri Quran TextStyle built from [MushafRenderConfig].
/// Mirrors [HifzuTypography.ayah] but with configurable font size.
TextStyle _quranStyle(MushafRenderConfig config, {double? fontSizeOverride}) {
  return TextStyle(
    fontFamily: 'AmiriQuran',
    color: config.textColor,
    fontSize: fontSizeOverride ?? config.fontSize,
    height: config.lineHeight,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.0,  // must be explicit 0 — prevents Poppins theme inheritance
    wordSpacing: 0.0,
    fontFeatures: HifzuTypography.quranFontFeatures,
  );
}

/// Shared [StrutStyle] to pin line height across platforms.
StrutStyle _quranStrut(MushafRenderConfig config, {double? fontSizeOverride}) {
  return HifzuTypography.quranStrut(
    fontSize: fontSizeOverride ?? config.fontSize,
    height: config.lineHeight,
  );
}

const _textHeightBehavior = TextHeightBehavior(
  applyHeightToFirstAscent: true,
  applyHeightToLastDescent: true,
);

// ─────────────────────────────────────────────────────────────────────────────

class _BasmalaLine extends StatelessWidget {
  const _BasmalaLine({required this.line, required this.config});

  final MushafLine line;
  final MushafRenderConfig config;

  @override
  Widget build(BuildContext context) {
    final fontSize = config.fontSize * 0.88;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HifzuSpacing.xs),
      child: Text(
        line.text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: _quranStyle(config, fontSizeOverride: fontSize),
        strutStyle: _quranStrut(config, fontSizeOverride: fontSize),
        textHeightBehavior: _textHeightBehavior,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SurahHeaderLine extends StatelessWidget {
  const _SurahHeaderLine({required this.line, required this.config});

  final MushafLine line;
  final MushafRenderConfig config;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HifzuSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(
              color: HifzuPalette.lavender,
              width: 1.0,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: HifzuSpacing.xs),
        child: Text(
          line.text,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: _quranStyle(config, fontSizeOverride: config.fontSize * 0.92)
              .copyWith(
                color: HifzuPalette.deepPurple,
                fontWeight: FontWeight.w700,
              ),
          strutStyle: _quranStrut(config, fontSizeOverride: config.fontSize * 0.92),
          textHeightBehavior: _textHeightBehavior,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _VerseLine extends StatelessWidget {
  const _VerseLine({required this.line, required this.config});

  final MushafLine line;
  final MushafRenderConfig config;

  @override
  Widget build(BuildContext context) {
    return Text(
      line.text,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.justify,
      style: _quranStyle(config),
      strutStyle: _quranStrut(config),
      textHeightBehavior: _textHeightBehavior,
    );
  }
}
