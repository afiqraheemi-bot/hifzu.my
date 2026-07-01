import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/features/mushaf/data/prototype/juz_amma_prototype_data.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';
import 'package:hifzu_mobile/features/mushaf/domain/renderer/mushaf_renderer.dart';
import 'package:hifzu_mobile/features/mushaf/widgets/mushaf_page_view.dart';
import 'package:hifzu_mobile/features/mushaf/widgets/prototype_mushaf_renderer.dart';

/// Developer-only debug page for the Mushaf renderer prototype.
///
/// ## Access
/// Route: /debug/mushaf — NOT linked from any production navigation.
/// Requires authentication (the app router redirects unauthenticated
/// users to onboarding — this is intentional for a dev tool).
///
/// ## Purpose
/// - Proves the overlay-composable rendering architecture
/// - Allows visual QA of Amiri Quran rendering on any device/platform
/// - Page navigation exercises the renderer across multiple page models
/// - Renderer switcher (future) will allow A/B comparison of renderers
///
/// ## What this page is NOT
/// - Not a production Quran reader
/// - Not linked to any Hafazan / Murajaah session
/// - No bookmarks, search, audio, or tajwid
class MushafDebugPage extends StatefulWidget {
  const MushafDebugPage({super.key});

  @override
  State<MushafDebugPage> createState() => _MushafDebugPageState();
}

class _MushafDebugPageState extends State<MushafDebugPage> {
  static const _renderer = PrototypeMushafRenderer();
  static const _config = MushafRenderConfig(
    fontSize: 24.0,
    lineHeight: 2.1,
    horizontalPadding: HifzuSpacing.xxl,
    verticalPadding: HifzuSpacing.xxl,
    interlineSpacing: 0.0,
  );

  static final _pages = JuzAmmaPrototypeData.pages;

  int _pageIndex = 0;
  bool _showDebugPanel = true;

  MushafPage get _currentPage => _pages[_pageIndex];

  void _prevPage() {
    if (_pageIndex > 0) setState(() => _pageIndex--);
  }

  void _nextPage() {
    if (_pageIndex < _pages.length - 1) setState(() => _pageIndex++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mushaf Renderer'),
            SizedBox(width: HifzuSpacing.sm),
            _PrototypeBadge(),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              _showDebugPanel ? Icons.info_rounded : Icons.info_outline_rounded,
            ),
            tooltip: 'Toggle debug panel',
            onPressed: () => setState(() => _showDebugPanel = !_showDebugPanel),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _PageContainer(
                    page: _currentPage,
                    renderer: _renderer,
                    config: _config,
                  ),
                  if (_showDebugPanel) _DebugPanel(page: _currentPage, renderer: _renderer),
                ],
              ),
            ),
          ),
          _PageNav(
            currentIndex: _pageIndex,
            pageCount: _pages.length,
            onPrev: _prevPage,
            onNext: _nextPage,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _PrototypeBadge extends StatelessWidget {
  const _PrototypeBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.sm,
        vertical: 2.0,
      ),
      decoration: BoxDecoration(
        color: HifzuPalette.warningSoft,
        border: Border.all(color: HifzuPalette.warning, width: 0.5),
        borderRadius: BorderRadius.circular(HifzuSpacing.xs),
      ),
      child: Text(
        'PROTOTYPE',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: HifzuPalette.gold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PageContainer extends StatelessWidget {
  const _PageContainer({
    required this.page,
    required this.renderer,
    required this.config,
  });

  final MushafPage page;
  final MushafRenderer renderer;
  final MushafRenderConfig config;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HifzuSpacing.lg),
          side: const BorderSide(color: HifzuPalette.border),
        ),
        color: config.backgroundColor,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(HifzuSpacing.lg),
          child: MushafPageView(
            page: page,
            renderer: renderer,
            config: config,
            // No overlays in prototype debug page.
            // To test an overlay, pass it here:
            //   overlays: [DemoHighlightOverlay()],
            overlays: const [],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DebugPanel extends StatelessWidget {
  const _DebugPanel({required this.page, required this.renderer});

  final MushafPage page;
  final MushafRenderer renderer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HifzuSpacing.lg, 0, HifzuSpacing.lg, HifzuSpacing.lg,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(HifzuSpacing.md),
        decoration: BoxDecoration(
          color: HifzuPalette.darkBackground.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(HifzuSpacing.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DebugRow('renderer',    renderer.rendererName),
            _DebugRow('page',        '${page.pageNumber}'),
            _DebugRow('juz',         '${page.juzNumber}'),
            _DebugRow('lines',       '${page.lineCount}'),
            _DebugRow('total words', '${_wordCount(page)}'),
            _DebugRow('bounding boxes', 'empty (prototype)'),
            _DebugRow('overlays',    'none active'),
          ],
        ),
      ),
    );
  }

  int _wordCount(MushafPage page) =>
      page.lines.fold(0, (sum, line) => sum + line.words.length);
}

class _DebugRow extends StatelessWidget {
  const _DebugRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: HifzuPalette.darkMuted,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                color: HifzuPalette.darkInk,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PageNav extends StatelessWidget {
  const _PageNav({
    required this.currentIndex,
    required this.pageCount,
    required this.onPrev,
    required this.onNext,
  });

  final int currentIndex;
  final int pageCount;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HifzuSpacing.lg,
          HifzuSpacing.sm,
          HifzuSpacing.lg,
          HifzuSpacing.md,
        ),
        child: Row(
          children: [
            IconButton.outlined(
              onPressed: currentIndex > 0 ? onPrev : null,
              icon: const Icon(Icons.chevron_left_rounded),
              tooltip: 'Previous page',
            ),
            Expanded(
              child: Text(
                'Page ${currentIndex + 1} of $pageCount',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: HifzuPalette.muted,
                ),
              ),
            ),
            IconButton.outlined(
              onPressed: currentIndex < pageCount - 1 ? onNext : null,
              icon: const Icon(Icons.chevron_right_rounded),
              tooltip: 'Next page',
            ),
          ],
        ),
      ),
    );
  }
}
