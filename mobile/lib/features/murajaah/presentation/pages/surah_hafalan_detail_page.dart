import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_empty_state.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_result.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_sheet.dart';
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
          ? const Center(child: Text('Pilih pelajar dahulu.'))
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
  // Cached from build() so dispose() can stop playback without using ref.
  AudioPlayer? _player;

  @override
  void dispose() {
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuatkan audio.')),
        );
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
    final group = widget.group;
    final targetText = group.entries.map((e) => e.ayahText).join(' ');
    final targetAyahs = group.entries
        .map((e) => RecitationTargetAyah(ayah: e.ayahNumber, text: e.ayahText))
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SemakBacaanSheet(
        contextCard: HifzuCard(
          color: HifzuPalette.surfaceAlt,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.name,
                style: const TextStyle(
                  color: HifzuPalette.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                group.rangeLabel,
                style: const TextStyle(color: HifzuPalette.muted),
              ),
            ],
          ),
        ),
        targetText: targetText,
        targetAyahs: targetAyahs,
        resultBuilder: (a) =>
            SemakBacaanResult(assessment: a, showAyahBreakdown: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          QuranText(entry.ayahText),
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
