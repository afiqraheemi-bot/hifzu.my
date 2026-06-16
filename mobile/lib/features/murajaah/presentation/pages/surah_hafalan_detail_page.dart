import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_empty_state.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/repositories/recitation_assessment_repository_impl.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/surah_hafalan_group.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/data/repositories/hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:just_audio/just_audio.dart';

class SurahHafalanDetailPage extends ConsumerWidget {
  const SurahHafalanDetailPage({
    required this.surahId,
    this.initialGroup,
    super.key,
  });

  final String surahId;
  final SurahHafalanGroup? initialGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = initialGroup;
    if (group != null) return _DetailScaffold(group: group);

    final childId = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hafalan Surah')),
      body: childId == null
          ? const Center(child: Text('Select a child first.'))
          : AsyncValueView(
              value: ref.watch(bankEntriesProvider(childId)),
              onRetry: () => ref.invalidate(bankEntriesProvider(childId)),
              data: (entries) {
                final groups = SurahHafalanGroup.fromEntries(entries);
                final matches = groups.where(
                  (candidate) => candidate.surahId == surahId,
                );
                if (matches.isEmpty) {
                  return const HifzuEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Hafalan tidak dijumpai.',
                    message: 'Kembali ke Murajaah dan pilih surah semula.',
                  );
                }
                return _DetailBody(group: matches.first);
              },
            ),
    );
  }
}

class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({required this.group});

  final SurahHafalanGroup group;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(group.name)),
    body: _DetailBody(group: group),
  );
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.group});

  final SurahHafalanGroup group;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _isPlaying = false;
  // Cached from build() so it can be accessed safely in dispose() without ref.
  AudioPlayer? _player;

  @override
  void dispose() {
    // Fire-and-forget stop — acceptable for disposal cleanup.
    _player?.stop();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    final player = _player;
    if (player == null) return;

    if (_isPlaying) {
      await player.stop();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }

    final entries = widget.group.entries;
    if (entries.isEmpty) return;

    final repo = ref.read(hafazanRepositoryProvider);
    List<Ayah> ayahs;
    try {
      ayahs = await repo.getAyahs(
        surahId: widget.group.surahId,
        from: entries.first.ayahNumber,
        to: entries.last.ayahNumber,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal memuatkan audio.')));
      }
      return;
    }

    final memorizedNumbers = entries.map((e) => e.ayahNumber).toSet();
    final toPlay = ayahs
        .where((a) => memorizedNumbers.contains(a.number) && a.audioUrl != null)
        .toList();

    if (toPlay.isEmpty) return;
    if (!mounted) return;
    setState(() => _isPlaying = true);

    for (final ayah in toPlay) {
      if (!_isPlaying || !mounted) break;
      try {
        await player.stop();
        await player.setUrl(ayah.audioUrl!);
        await player.play();
        await player.playerStateStream.firstWhere(
          (s) => s.processingState == ProcessingState.completed,
        );
      } catch (_) {
        break;
      }
    }

    if (mounted) setState(() => _isPlaying = false);
  }

  void _openRecitationCheck() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RecitationCheckSheet(group: widget.group),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch keeps the autoDispose provider alive while the page is mounted.
    // The cached _player field lets dispose() stop playback without using ref.
    _player = ref.watch(qariAudioPlayerProvider);

    return HifzuPage(
      child: ListView(
        padding: HifzuPageInsets.list,
        children: [
          HifzuCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.group.name,
                            style: const TextStyle(
                              color: HifzuPalette.ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${widget.group.entries.length}/${widget.group.totalAyahs} ayat · ${widget.group.rangeLabel}',
                            style: const TextStyle(color: HifzuPalette.muted),
                          ),
                        ],
                      ),
                    ),
                    HifzuStatusPill(
                      label: widget.group.highestStatusLabel,
                      tone: widget.group.statusTone,
                    ),
                  ],
                ),
                const SizedBox(height: HifzuSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _DetailMetric(
                        label: 'Purata retensi',
                        value: widget.group.averageRetention == null
                            ? 'Baru'
                            : '${widget.group.averageRetention!.round()}%',
                      ),
                    ),
                    const SizedBox(width: HifzuSpacing.sm),
                    Expanded(
                      child: _DetailMetric(
                        label: 'Murajaah seterusnya',
                        value: widget.group.nextRevisionLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: HifzuSpacing.lg),
          ...widget.group.entries.map((entry) => _AyahCard(entry: entry)),
          const SizedBox(height: HifzuSpacing.sm),
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(
              _isPlaying ? Icons.stop_rounded : Icons.headphones_rounded,
            ),
            label: Text(
              _isPlaying ? 'Sedang dimainkan...' : 'Dengar Bacaan Qari',
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          FilledButton.icon(
            onPressed: _openRecitationCheck,
            icon: const Icon(Icons.mic_none_rounded),
            label: const Text('Semak Bacaan'),
          ),
        ],
      ),
    );
  }
}

class _RecitationCheckSheet extends ConsumerStatefulWidget {
  const _RecitationCheckSheet({required this.group});

  final SurahHafalanGroup group;

  @override
  ConsumerState<_RecitationCheckSheet> createState() =>
      _RecitationCheckSheetState();
}

class _RecitationCheckSheetState extends ConsumerState<_RecitationCheckSheet> {
  bool _isRecording = false;
  bool _isChecking = false;
  int _seconds = 0;
  Timer? _timer;
  Future<String>? _recording;
  String? _message;
  bool _messageIsError = false;
  RecitationAssessment? _assessment;
  ArabicSpeechRecognizer? _recognizer;

  String get _targetText =>
      widget.group.entries.map((entry) => entry.ayahText).join(' ');

  @override
  void dispose() {
    _timer?.cancel();
    _recognizer?.cancel();
    super.dispose();
  }

  void _startRecording() {
    final recognizer = ref.read(arabicSpeechRecognizerProvider);
    _recognizer = recognizer;
    _timer?.cancel();
    setState(() {
      _seconds = 0;
      _isRecording = true;
      _isChecking = false;
      _message = null;
      _messageIsError = false;
      _assessment = null;
      _recording = recognizer.listen().catchError((_) => '');
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  Future<void> _stopAndCheck() async {
    final recording = _recording;
    final recognizer = _recognizer;
    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _isChecking = true;
      _message = 'Sedang menyemak bacaan...';
      _messageIsError = false;
    });

    await recognizer?.stop();

    String transcript = '';
    try {
      transcript =
          (await recording?.timeout(
            const Duration(seconds: 2),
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

    try {
      final assessment = await ref
          .read(recitationAssessmentRepositoryProvider)
          .assess(targetText: _targetText, transcript: transcript.trim());
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _message = null;
        _assessment = assessment;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _message = 'Fungsi semak bacaan akan diaktifkan dalam fasa seterusnya.';
        _messageIsError = false;
      });
    }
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
                    'Semak Bacaan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: HifzuPalette.ink,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: HifzuSpacing.sm),
            HifzuCard(
              color: HifzuPalette.surfaceAlt,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.group.name,
                    style: const TextStyle(
                      color: HifzuPalette.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    widget.group.rangeLabel,
                    style: const TextStyle(color: HifzuPalette.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            if (_isRecording) ...[
              HifzuCard(
                color: HifzuPalette.softPurple,
                child: Column(
                  children: [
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
              _AssessmentCard(assessment: _assessment!),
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

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({required this.assessment});

  final RecitationAssessment assessment;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Keputusan semak bacaan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: HifzuPalette.ink,
                  ),
                ),
              ),
              HifzuStatusPill(
                label: '${assessment.accuracyScore.round()}%',
                tone: assessment.accuracyScore >= 80
                    ? HifzuPillTone.success
                    : HifzuPillTone.warning,
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.md),
          Text(
            'Teks dikesan: ${assessment.transcript}',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: HifzuPalette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: HifzuSpacing.lg),
          Wrap(
            alignment: WrapAlignment.end,
            textDirection: TextDirection.rtl,
            spacing: HifzuSpacing.xs,
            runSpacing: HifzuSpacing.xs,
            children: assessment.words
                .where((word) => word.target != null)
                .map((word) => _WordChip(word: word))
                .toList(),
          ),
          if (assessment.errors.isNotEmpty) ...[
            const SizedBox(height: HifzuSpacing.lg),
            const Text(
              'Lokasi perlu diperbaiki',
              style: TextStyle(
                color: HifzuPalette.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: HifzuSpacing.sm),
            ...assessment.errors.map(
              (error) => Text(
                'Perkataan ${error.index + 1}: ${error.target ?? '-'}'
                ' → ${error.spoken ?? 'tertinggal'}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(color: HifzuPalette.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word});

  final RecitationWordAssessment word;

  @override
  Widget build(BuildContext context) {
    final isCorrect = word.isCorrect;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.sm,
        vertical: HifzuSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isCorrect ? HifzuPalette.successSoft : HifzuPalette.dangerSoft,
        borderRadius: BorderRadius.circular(HifzuRadii.sm),
        border: Border.all(
          color: isCorrect ? HifzuPalette.success : HifzuPalette.danger,
        ),
      ),
      child: Text(
        word.target ?? '',
        textDirection: TextDirection.rtl,
        style: HifzuTypography.ayahPreview(
          color: isCorrect ? HifzuPalette.success : HifzuPalette.danger,
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(HifzuSpacing.md),
    decoration: BoxDecoration(
      color: HifzuPalette.surfaceAlt,
      borderRadius: BorderRadius.circular(HifzuRadii.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: HifzuPalette.muted, fontSize: 11),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({required this.entry});

  final BankEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: HifzuSpacing.md),
    child: HifzuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ayah ${entry.ayahNumber}',
            style: const TextStyle(
              color: HifzuPalette.deepPurple,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          Text(
            entry.ayahText,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: HifzuTypography.ayah(),
          ),
          if (entry.translation != null) ...[
            const SizedBox(height: HifzuSpacing.sm),
            Text(
              entry.translation!,
              style: const TextStyle(color: HifzuPalette.muted),
            ),
          ],
        ],
      ),
    ),
  );
}
