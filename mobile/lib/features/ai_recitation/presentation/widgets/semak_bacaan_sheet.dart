import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_haptics.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/repositories/recitation_assessment_repository_impl.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

/// Shared bottom-sheet recording UI used by both Hafazan and Murajaah
/// Semak Bacaan flows. Callers supply:
///   [contextCard]    — widget displaying the target (surah/ayah info)
///   [targetText]     — concatenated expected text
///   [targetAyahs]    — per-ayah breakdown sent to the assessment API
///   [resultBuilder]  — builds the result card from the assessment response
class SemakBacaanSheet extends ConsumerStatefulWidget {
  const SemakBacaanSheet({
    required this.contextCard,
    required this.targetText,
    required this.targetAyahs,
    required this.resultBuilder,
    this.title = 'Semak Bacaan',
    super.key,
  });

  final Widget contextCard;
  final String targetText;
  final List<RecitationTargetAyah> targetAyahs;
  final Widget Function(RecitationAssessment) resultBuilder;
  final String title;

  @override
  ConsumerState<SemakBacaanSheet> createState() => _SemakBacaanSheetState();
}

class _SemakBacaanSheetState extends ConsumerState<SemakBacaanSheet>
    with SingleTickerProviderStateMixin {
  static const _recognitionFlushDelay = Duration(milliseconds: 700);

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _isRecording = false;
  bool _isChecking = false;
  int _seconds = 0;
  Timer? _timer;
  Future<String>? _recording;
  ArabicSpeechRecognizer? _recognizer;
  RecitationAudioRecorder? _audioRecorder;
  bool _usingBackendAudio = false;
  RecitationAssessment? _assessment;
  double? _previousScore;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnimation = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timer?.cancel();
    _recognizer?.cancel();
    _audioRecorder?.cancel();
    super.dispose();
  }

  void _startRecording() {
    unawaited(_startRecordingFlow());
  }

  Future<void> _startRecordingFlow() async {
    final recognizer = ref.read(arabicSpeechRecognizerProvider);
    _recognizer = recognizer;
    _timer?.cancel();

    _audioRecorder = null;
    _usingBackendAudio = false;
    setState(() {
      _seconds = 0;
      _isRecording = true;
      _isChecking = false;
      _message = null;
      _messageIsError = false;
      _assessment = null;
      _recording = recognizer.listen().catchError((_) => '');
    });
    _pulseController.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });

    RecitationAudioRecorder? audioRecorder;
    try {
      final recorder = ref.read(recitationAudioRecorderProvider);
      await recorder.start();
      audioRecorder = recorder;
    } catch (_) {
      audioRecorder = null;
    }

    if (!mounted) {
      await audioRecorder?.cancel();
      return;
    }

    _audioRecorder = audioRecorder;
    _usingBackendAudio = audioRecorder != null;
  }

  Future<void> _stopAndCheck() async {
    final recording = _recording;
    final recognizer = _recognizer;
    final audioRecorder = _audioRecorder;
    final usingBackendAudio = _usingBackendAudio;
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    setState(() {
      _isRecording = false;
      _isChecking = true;
      _message = 'Sedang menyemak bacaan...';
      _messageIsError = false;
    });

    RecordedRecitationAudio? audio;
    if (usingBackendAudio) {
      try {
        audio = await audioRecorder?.stop();
      } catch (_) {
        audio = null;
      }
    } else {
      await Future<void>.delayed(_recognitionFlushDelay);
    }
    await recognizer?.stop();

    if (usingBackendAudio && audio != null) {
      try {
        final assessment = await ref
            .read(recitationAssessmentRepositoryProvider)
            .assessAudio(
              targetText: widget.targetText,
              audio: audio,
              targetAyahs: widget.targetAyahs,
            );
        if (!mounted) return;
        _completeAssessment(assessment, browserFallback: false);
        return;
      } catch (_) {
        if (kDebugMode) {
          debugPrint(
            'Backend audio assessment failed; falling back to browser STT.',
          );
        }
        // Fall through to browser STT path below.
      }
    }

    String transcript = '';
    try {
      // Wait up to 6 s for the recogniser to flush its final result after stop().
      transcript =
          (await recording?.timeout(
            const Duration(seconds: 6),
            onTimeout: () => '',
          )) ??
          '';
    } catch (_) {
      transcript = '';
    }

    if (transcript.trim().isEmpty) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _message = 'Tiada bacaan dikesan. Sila cuba semula.';
        _messageIsError = true;
      });
      return;
    }

    if (kDebugMode) {
      debugPrint('Semak Bacaan target: ${widget.targetText}');
      debugPrint('Semak Bacaan transcript: ${transcript.trim()}');
      debugPrint(
        'Semak Bacaan STT metadata: '
        'confidence=${recognizer?.lastMetadata?.transcriptConfidence}, '
        'alternatives=${recognizer?.lastMetadata?.alternatives.length ?? 0}, '
        'word_timestamps=${recognizer?.lastMetadata?.hasTimestamps ?? false}, '
        'duration_ms=${recognizer?.lastMetadata?.duration?.inMilliseconds}',
      );
      debugPrint(
        'Semak Bacaan target ayahs: '
        '${widget.targetAyahs.map((ayah) => '${ayah.ayah}:${ayah.text}').join(' | ')}',
      );
    }

    try {
      final assessment = await ref
          .read(recitationAssessmentRepositoryProvider)
          .assess(
            targetText: widget.targetText,
            transcript: transcript.trim(),
            targetAyahs: widget.targetAyahs,
            speechMetadata: recognizer?.lastMetadata,
          );
      if (!mounted) return;
      _completeAssessment(assessment, browserFallback: true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _message = 'Semak bacaan tidak dapat dijalankan sekarang. Cuba lagi.';
        _messageIsError = false;
      });
    }
  }

  void _completeAssessment(
    RecitationAssessment assessment, {
    bool browserFallback = false,
  }) {
    final stamped = browserFallback
        ? assessment.copyWith(usedBrowserSttFallback: true)
        : assessment;
    setState(() {
      _isChecking = false;
      _message = null;
      _previousScore = _assessment?.accuracyScore;
      _assessment = stamped;
    });
    unawaited(ref.read(recitationHapticsProvider).notifyAssessment(stamped));
    ref
        .read(pilotAnalyticsProvider)
        .logEvent(
          PilotEvent.semakBacaanCompleted,
          properties: {
            'score': assessment.accuracyScore.round(),
            'ayah_count': assessment.ayahs.length,
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: HifzuSpacing.lg,
        right: HifzuSpacing.lg,
        top: HifzuSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + HifzuSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: HifzuPalette.ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: HifzuSpacing.sm),
            widget.contextCard,
            const SizedBox(height: HifzuSpacing.lg),
            if (_isRecording) ...[
              HifzuCard(
                color: HifzuPalette.softPurple,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (_, child) =>
                          Opacity(opacity: _pulseAnimation.value, child: child),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: HifzuPalette.deepPurple,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.xs),
                    const Text(
                      'Sedang merakam...',
                      style: TextStyle(
                        color: HifzuPalette.deepPurple,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.sm),
                    Text(
                      _formatTimer(_seconds),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: HifzuPalette.deepPurple,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    QuranText(
                      widget.targetText,
                      textAlign: TextAlign.center,
                      size: QuranTextSize.preview,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HifzuSpacing.md),
              FilledButton.icon(
                onPressed: _stopAndCheck,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Henti & Semak'),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: _isChecking ? null : _startRecording,
                icon: const Icon(Icons.mic_none_rounded),
                label: const Text('Mula Rakam'),
              ),
            ],
            if (_isChecking) ...[
              const SizedBox(height: HifzuSpacing.md),
              const HifzuCard(
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: HifzuSpacing.md),
                    Expanded(child: Text('Sedang menyemak bacaan...')),
                  ],
                ),
              ),
            ],
            if (_message != null && !_isChecking) ...[
              const SizedBox(height: HifzuSpacing.md),
              HifzuCard(
                color: _messageIsError
                    ? HifzuPalette.dangerSoft
                    : HifzuPalette.softPurple,
                child: Text(
                  _message!,
                  style: TextStyle(
                    color: _messageIsError
                        ? HifzuPalette.danger
                        : HifzuPalette.deepPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            if (_assessment != null) ...[
              const SizedBox(height: HifzuSpacing.md),
              if (_previousScore != null) ...[
                _ProgressTrendRow(
                  previous: _previousScore!,
                  current: _assessment!.accuracyScore,
                ),
                const SizedBox(height: HifzuSpacing.sm),
              ],
              widget.resultBuilder(_assessment!),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remaining.toString().padLeft(2, '0')}';
  }
}

class _ProgressTrendRow extends StatelessWidget {
  const _ProgressTrendRow({required this.previous, required this.current});

  final double previous;
  final double current;

  @override
  Widget build(BuildContext context) {
    final diff = current - previous;
    final improved = diff > 0;
    final diffRounded = diff.round().abs();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: improved ? HifzuPalette.successSoft : HifzuPalette.warningSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ScoreColumn(
            label: 'Percubaan lepas',
            score: previous.round(),
            color: HifzuPalette.muted,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HifzuSpacing.md),
            child: Icon(
              improved
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: improved ? HifzuPalette.success : HifzuPalette.warning,
            ),
          ),
          _ScoreColumn(
            label: 'Hari ini',
            score: current.round(),
            color: improved ? HifzuPalette.success : HifzuPalette.warning,
          ),
          if (diffRounded > 0) ...[
            const SizedBox(width: HifzuSpacing.sm),
            Text(
              '(${improved ? '+' : '-'}$diffRounded%)',
              style: TextStyle(
                color: improved ? HifzuPalette.success : HifzuPalette.warning,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: HifzuPalette.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '$score%',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
