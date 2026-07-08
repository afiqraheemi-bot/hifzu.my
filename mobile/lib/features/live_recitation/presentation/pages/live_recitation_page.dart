import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_controller.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/widgets/live_word_display.dart';

class LiveRecitationPage extends ConsumerStatefulWidget {
  const LiveRecitationPage({
    required this.targetText,
    this.surahName,
    this.ayahNumber,
    this.mode = LiveRecitationMode.hafazan,
    super.key,
  });

  static const batchFallbackResult = 'batch_fallback';

  final String targetText;
  final String? surahName;
  final int? ayahNumber;
  final LiveRecitationMode mode;

  @override
  ConsumerState<LiveRecitationPage> createState() => _LiveRecitationPageState();
}

class _LiveRecitationPageState extends ConsumerState<LiveRecitationPage> {
  late List<String> _displayWords;
  late LiveRecitationController _controller;

  @override
  void initState() {
    super.initState();
    _displayWords = _displayTokens(widget.targetText);
    _controller = ref.read(liveRecitationControllerProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.start(widget.targetText);
    });
  }

  @override
  void dispose() {
    unawaited(_controller.stop().catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(liveRecitationControllerProvider);

    final matchResults = session.matchResults.isEmpty
        ? List.generate(
            _displayWords.length,
            (i) => WordMatchResult.pending(_displayWords[i], i),
          )
        : session.matchResults;

    final title = widget.surahName != null && widget.ayahNumber != null
        ? '${widget.surahName} · Ayah ${widget.ayahNumber}'
        : widget.surahName ?? 'Tilawah Langsung';
    final modeLabel = switch (widget.mode) {
      LiveRecitationMode.mutalaah => 'Mutalaah',
      LiveRecitationMode.hafazan => 'Hafazan',
      LiveRecitationMode.murajaah => 'Murajaah',
    };
    final isMutalaah = widget.mode == LiveRecitationMode.mutalaah;

    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        backgroundColor: HifzuPalette.cream,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Tutup',
          icon: const Icon(Icons.close_rounded),
          onPressed: _exitToHome,
        ),
        title: Text(title),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: HifzuSpacing.md),
            child: _LiveIndicator(session: session),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                HifzuSpacing.lg,
                HifzuSpacing.md,
                HifzuSpacing.lg,
                HifzuSpacing.xxl,
              ),
              children: [
                // ── Live word tracking ────────────────────────────────────
                HifzuCard(
                  padding: const EdgeInsets.all(HifzuSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HifzuBadge(
                        label: modeLabel,
                        tone: HifzuBadgeTone.info,
                        semanticLabel: 'Mod bacaan langsung $modeLabel',
                      ),
                      const SizedBox(height: HifzuSpacing.md),
                      Text(
                        isMutalaah
                            ? 'Baca sambil melihat ayat.'
                            : 'Baca ayat ini daripada ingatan.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: HifzuPalette.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isMutalaah) ...[
                        const SizedBox(height: HifzuSpacing.lg),
                        QuranText(
                          widget.targetText,
                          textAlign: TextAlign.right,
                        ),
                      ],
                      const SizedBox(height: HifzuSpacing.lg),
                      LiveWordDisplay(
                        words: _displayWords,
                        matchResults: matchResults,
                        activePointer: session.wordPointer,
                        hidePendingWords: !isMutalaah,
                      ),
                    ],
                  ),
                ),

                // ── State-specific feedback ───────────────────────────────
                const SizedBox(height: HifzuSpacing.md),

                if (session.isConnecting) ...[
                  _StatusCard(
                    icon: Icons.wifi,
                    message: 'Menyambung ke AI...',
                    color: HifzuPalette.muted,
                    showSpinner: true,
                  ),
                ],

                if (session.isReconnecting) ...[
                  _StatusCard(
                    icon: Icons.wifi_off,
                    message: 'Sambungan terputus. Menyambung semula...',
                    color: HifzuPalette.warning,
                    showSpinner: true,
                  ),
                ],

                if (session.isCompleted) ...[
                  _ResultCard(
                    session: session,
                    totalWords: _displayWords.length,
                    onRetry: () => _controller.restart(widget.targetText),
                    onDone: _finishResult,
                  ),
                ],

                if (session.hasError) ...[
                  HifzuCard(
                    child: HifzuEmptyState(
                      icon: Icons.wifi_off,
                      title: 'Sambungan langsung tidak dapat disambungkan',
                      body:
                          'Sambungan langsung tidak stabil. Gunakan Semak Bacaan biasa.',
                      ctaLabel: 'Guna Semak Bacaan biasa',
                      onCtaPressed: () => Navigator.of(
                        context,
                      ).pop(LiveRecitationPage.batchFallbackResult),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exitToHome() async {
    await _stopLiveSession();
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    context.go(AppRoutes.dashboard);
  }

  Future<void> _finishResult() async {
    final session = ref.read(liveRecitationControllerProvider);
    await _stopLiveSession();
    if (!mounted) return;
    if (widget.mode == LiveRecitationMode.mutalaah &&
        Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    if (widget.mode == LiveRecitationMode.murajaah &&
        Navigator.of(context).canPop()) {
      String? result;
      if (session.isCompleted && _displayWords.isNotEmpty) {
        final accuracy = session.correctWords * 100 ~/ _displayWords.length;
        result = 'accuracy:$accuracy';
      }
      Navigator.of(context).pop(result);
      return;
    }
    context.go(AppRoutes.dashboard);
  }

  Future<void> _stopLiveSession() {
    return _controller
        .stop()
        .timeout(const Duration(milliseconds: 500), onTimeout: () {})
        .catchError((_) {});
  }
}

/// Splits [text] into display tokens aligned with the comparison engine.
///
/// Keeps original Uthmani word strings (with harakat) for rendering via
/// [QuranText], but filters tokens that [QuranArabicNormalizer.tokenize]
/// would also discard, so [words.length == matchResults.length] holds for
/// every ayah in the Quran. Filtered tokens include:
///   - Unicode Quran marks U+06D6–U+06ED (ۖ ۚ ۗ ۛ ۞ ۩ …).
///   - Named annotation tokens (ج م س قلى صلى).
List<String> _displayTokens(String text) {
  return text
      .split(RegExp(r'\s+'))
      .where((word) {
        final trimmed = word.trim();
        return trimmed.isNotEmpty &&
            !QuranArabicNormalizer.isDisplayOnlyToken(trimmed);
      })
      .toList(growable: false);
}

// ── Live indicator ────────────────────────────────────────────────────────────

class _LiveIndicator extends StatelessWidget {
  const _LiveIndicator({required this.session});

  final LiveRecitationSession session;

  @override
  Widget build(BuildContext context) {
    final isLive = session.isListening;
    final isReconnecting = session.isReconnecting;

    final color = isLive
        ? HifzuPalette.teal
        : isReconnecting
        ? HifzuPalette.warning
        : HifzuPalette.muted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          isLive
              ? 'LIVE'
              : isReconnecting
              ? 'Menyambung...'
              : session.isConnecting
              ? 'Menyambung...'
              : '',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ── Status card (connecting / reconnecting) ───────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.message,
    required this.color,
    required this.showSpinner,
  });

  final IconData icon;
  final String message;
  final Color color;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return HifzuCard.soft(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Row(
        children: [
          if (showSpinner)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            )
          else
            Icon(icon, color: color, size: 18),
          const SizedBox(width: HifzuSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Result card ───────────────────────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.session,
    required this.totalWords,
    required this.onRetry,
    required this.onDone,
  });

  final LiveRecitationSession session;
  final int totalWords;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final correct = session.correctWords;
    final mistakes = session.mistakeWords;
    final accuracy = totalWords == 0 ? 0 : (correct * 100 ~/ totalWords);
    final duration = session.sessionDuration;
    final durationLabel = duration != null ? '${duration.inSeconds}s' : null;

    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HifzuSectionHeader(title: 'Hasil Bacaan'),
          const SizedBox(height: HifzuSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  value: '$accuracy%',
                  label: 'Ketepatan',
                  color: accuracy >= 80
                      ? HifzuPalette.tarteelCorrect
                      : HifzuPalette.warning,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: '$correct',
                  label: 'Tepat',
                  color: HifzuPalette.tarteelCorrect,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: '$mistakes',
                  label: 'Perlu baiki',
                  color: mistakes > 0
                      ? HifzuPalette.tarteelStuck
                      : HifzuPalette.muted,
                ),
              ),
              if (durationLabel != null)
                Expanded(
                  child: _Stat(
                    value: durationLabel,
                    label: 'Masa',
                    color: HifzuPalette.muted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.lg),
          HifzuButton.primary(label: 'Ulang Bacaan', onPressed: onRetry),
          const SizedBox(height: HifzuSpacing.sm),
          HifzuButton.outline(label: 'Selesai', onPressed: onDone),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: HifzuPalette.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
