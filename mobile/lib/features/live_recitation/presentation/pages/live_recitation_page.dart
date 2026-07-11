import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_controller.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/learning_flow_contract.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/widgets/live_word_display.dart';

class LiveRecitationPage extends ConsumerStatefulWidget {
  const LiveRecitationPage({
    required this.targetText,
    this.surahNumber,
    this.surahName,
    this.ayahNumber,
    this.mode = LiveRecitationMode.hafazan,
    this.hasNextAyah = false,
    super.key,
  });

  static const nextResultPrefix = 'next:';

  final String targetText;
  final int? surahNumber;
  final String? surahName;
  final int? ayahNumber;
  final LiveRecitationMode mode;
  final bool hasNextAyah;

  @override
  ConsumerState<LiveRecitationPage> createState() => _LiveRecitationPageState();
}

class _LiveRecitationPageState extends ConsumerState<LiveRecitationPage> {
  late List<String> _displayWords;
  late LiveRecitationController _controller;
  late LearningFlowContract _flowContract;

  @override
  void initState() {
    super.initState();
    _displayWords = _displayTokens(
      widget.targetText,
      surahNumber: widget.surahNumber,
      ayahNumber: widget.ayahNumber,
    );
    _flowContract = LearningFlowContract.forMode(widget.mode);
    _controller = ref.read(liveRecitationControllerProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.start(
          widget.targetText,
          mode: widget.mode,
          surahNumber: widget.surahNumber,
          ayahNumber: widget.ayahNumber,
        );
      }
    });
  }

  @override
  void dispose() {
    unawaited(_controller.stop(complete: false).catchError((_) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(liveRecitationControllerProvider);

    final title = widget.surahName != null && widget.ayahNumber != null
        ? '${widget.surahName} · Ayah ${widget.ayahNumber}'
        : widget.surahName ?? 'Tilawah Langsung';
    final modeLabel = switch (widget.mode) {
      LiveRecitationMode.mutalaah => 'Mutalaah',
      LiveRecitationMode.hafazan => 'Hafazan',
      LiveRecitationMode.murajaah => 'Murajaah',
    };
    final revealPendingWords = widget.mode == LiveRecitationMode.mutalaah;
    final instruction = revealPendingWords
        ? 'Baca dengan tenang. Warna perkataan akan berubah seiring bacaan.'
        : 'Baca daripada ingatan. Ayat akan muncul seiring bacaan.';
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
          HifzuHomeButton(onPressed: _exitToHome),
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
                  padding: EdgeInsets.all(
                    session.isCompleted ? HifzuSpacing.md : HifzuSpacing.xl,
                  ),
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
                        instruction,
                        textAlign: TextAlign.center,
                        style: HifzuTypography.titleSmall.copyWith(
                          color: HifzuPalette.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(
                        height: session.isCompleted
                            ? HifzuSpacing.sm
                            : HifzuSpacing.lg,
                      ),
                      LiveWordDisplay(
                        words: _displayWords,
                        matchResults: session.matchResults,
                        activePointer: session.wordPointer,
                        revealPendingWords: revealPendingWords,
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

                if (session.isListening) ...[
                  _ActiveControlsCard(
                    hasProgress: session.matchResults.any(
                      (result) => !result.isPending,
                    ),
                    onFinish: _completeNow,
                  ),
                ],

                if (session.isCompleted) ...[
                  _ResultCard(
                    session: session,
                    totalWords: _displayWords.length,
                    showNext: widget.hasNextAyah,
                    onRetry: () => _controller.restart(
                      widget.targetText,
                      mode: widget.mode,
                      surahNumber: widget.surahNumber,
                      ayahNumber: widget.ayahNumber,
                    ),
                    onNext: _finishAndContinue,
                    onDone: _finishResult,
                  ),
                ],

                if (session.hasError) ...[
                  HifzuCard(
                    child: HifzuEmptyState(
                      icon: Icons.wifi_off,
                      title: 'Sambungan langsung tidak dapat disambungkan',
                      body:
                          'Sambungan langsung tidak stabil. Sila cuba semula.',
                      ctaLabel: 'Cuba semula',
                      onCtaPressed: () => _controller.restart(
                        widget.targetText,
                        mode: widget.mode,
                        surahNumber: widget.surahNumber,
                        ayahNumber: widget.ayahNumber,
                      ),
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
    popOrGo(context, AppRoutes.dashboard);
  }

  Future<void> _finishResult() async {
    final session = ref.read(liveRecitationControllerProvider);
    final accuracy = _accuracyFor(session);
    await _stopLiveSession();
    if (!mounted) return;
    popOrGo(context, AppRoutes.dashboard, result: _resultPayload(accuracy));
  }

  Future<void> _finishAndContinue() async {
    final session = ref.read(liveRecitationControllerProvider);
    final accuracy = _accuracyFor(session);
    await _stopLiveSession();
    if (!mounted) return;
    popOrGo(
      context,
      AppRoutes.dashboard,
      result: '${LiveRecitationPage.nextResultPrefix}$accuracy',
    );
  }

  void _completeNow() {
    unawaited(_controller.stop().catchError((_) {}));
  }

  int _accuracyFor(LiveRecitationSession session) {
    if (_displayWords.isEmpty) return 0;
    return session.correctWords * 100 ~/ _displayWords.length;
  }

  String? _resultPayload(int accuracy) {
    return _flowContract.resultPayload(accuracy);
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
/// [QuranText]. Display-only waqaf/annotation tokens are preserved visually by
/// attaching them to the nearest recited word, so [words.length] still matches
/// [QuranArabicNormalizer.tokenize] for every ayah in the Quran.
List<String> _displayTokens(String text, {int? surahNumber, int? ayahNumber}) {
  return QuranArabicNormalizer.displayTokens(
    text,
    surahNumber: surahNumber,
    ayahNumber: ayahNumber,
  );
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

class _ActiveControlsCard extends StatelessWidget {
  const _ActiveControlsCard({
    required this.hasProgress,
    required this.onFinish,
  });

  final bool hasProgress;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return HifzuCard.soft(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasProgress
                ? 'Selesai membaca? Semak sekarang untuk lihat keputusan.'
                : 'Mikrofon aktif. Teruskan bacaan seperti biasa.',
            textAlign: TextAlign.center,
            style: HifzuTypography.bodySmall.copyWith(
              color: HifzuPalette.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          HifzuButton.primary(
            label: 'Semak sekarang',
            icon: const Icon(Icons.check_circle_outline_rounded),
            onPressed: onFinish,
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
    required this.showNext,
    required this.onRetry,
    required this.onNext,
    required this.onDone,
  });

  final LiveRecitationSession session;
  final int totalWords;
  final bool showNext;
  final VoidCallback onRetry;
  final VoidCallback onNext;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final correct = session.correctWords;
    final mistakes = session.mistakeWords;
    final accuracy = totalWords == 0 ? 0 : (correct * 100 ~/ totalWords);
    final duration = session.sessionDuration;
    final durationLabel = duration != null ? '${duration.inSeconds}s' : null;
    final coach = _coachFor(accuracy, mistakes);

    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Hasil Bacaan',
            style: HifzuTypography.titleSmall.copyWith(
              color: HifzuPalette.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          _CoachBanner(coach: coach),
          const SizedBox(height: HifzuSpacing.sm),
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
          const SizedBox(height: HifzuSpacing.sm),
          if (showNext) ...[
            HifzuButton.primary(
              label: 'Ayat seterusnya',
              icon: const Icon(Icons.arrow_forward_rounded),
              onPressed: onNext,
            ),
            const SizedBox(height: HifzuSpacing.xs),
          ],
          Row(
            children: [
              Expanded(
                child: HifzuButton.outline(
                  label: 'Ulang Bacaan',
                  icon: const Icon(Icons.replay_rounded),
                  onPressed: onRetry,
                ),
              ),
              const SizedBox(width: HifzuSpacing.sm),
              Expanded(
                child: showNext
                    ? HifzuButton.ghost(label: 'Selesai', onPressed: onDone)
                    : HifzuButton.primary(label: 'Selesai', onPressed: onDone),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _CoachResult _coachFor(int accuracy, int mistakes) {
    if (accuracy >= 90 && mistakes == 0) {
      return const _CoachResult(
        title: 'Mantap',
        message: 'Bacaan sepadan. Teruskan momentum ayat berikutnya.',
        color: HifzuPalette.tarteelCorrect,
        icon: Icons.check_circle_rounded,
      );
    }
    if (accuracy >= 75) {
      return const _CoachResult(
        title: 'Hampir tepat',
        message: 'Ada sedikit bahagian perlu diulang sebelum teruskan.',
        color: HifzuPalette.warning,
        icon: Icons.tips_and_updates_rounded,
      );
    }
    return const _CoachResult(
      title: 'Ulang sekali lagi',
      message: 'Ambil nafas, ulang bacaan dengan lebih perlahan.',
      color: HifzuPalette.tarteelStuck,
      icon: Icons.replay_circle_filled_rounded,
    );
  }
}

class _CoachResult {
  const _CoachResult({
    required this.title,
    required this.message,
    required this.color,
    required this.icon,
  });

  final String title;
  final String message;
  final Color color;
  final IconData icon;
}

class _CoachBanner extends StatelessWidget {
  const _CoachBanner({required this.coach});

  final _CoachResult coach;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: coach.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
        border: Border.all(color: coach.color.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.md,
          vertical: HifzuSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(coach.icon, color: coach.color, size: 22),
            const SizedBox(width: HifzuSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coach.title,
                    style: HifzuTypography.titleSmall.copyWith(
                      color: HifzuPalette.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    coach.message,
                    style: HifzuTypography.bodySmall.copyWith(
                      color: HifzuPalette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
            fontSize: 18,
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
