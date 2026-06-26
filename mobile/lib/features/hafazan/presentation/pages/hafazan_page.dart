import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_result_stat.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_result.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_sheet.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:just_audio/just_audio.dart';

class HafazanPage extends ConsumerStatefulWidget {
  const HafazanPage({super.key});

  @override
  ConsumerState<HafazanPage> createState() => _HafazanPageState();
}

class _HafazanPageState extends ConsumerState<HafazanPage> {
  bool _audioLoading = false;
  AudioPlayer? _audioPlayer;

  void _openCurrentAyahCheck(HafazanFlowState value) {
    final target =
        value.mission.surahs.isEmpty ? null : value.mission.surahs.first;
    final ayah = value.current.ayah;
    final surahName = target?.name ?? 'Surah';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SemakBacaanSheet(
        title: 'Semak Bacaan Ayat Ini',
        contextCard: HifzuCard(
          color: HifzuPalette.surfaceAlt,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                surahName,
                style: const TextStyle(
                  color: HifzuPalette.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Ayah ${ayah.number}',
                style: const TextStyle(color: HifzuPalette.muted),
              ),
              const SizedBox(height: HifzuSpacing.md),
              QuranText(ayah.text, size: QuranTextSize.preview),
            ],
          ),
        ),
        targetText: ayah.text,
        targetAyahs: [RecitationTargetAyah(ayah: ayah.number, text: ayah.text)],
        resultBuilder: (a) => SemakBacaanResult(assessment: a),
      ),
    );
  }

  Future<void> _listen(String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio tidak tersedia untuk ayat ini.')),
      );
      return;
    }

    setState(() => _audioLoading = true);
    try {
      final player = ref.read(hafazanAudioPlayerProvider);
      await player.stop();
      await player.setUrl(url);
      await player.play();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Audio tidak dapat dimainkan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _audioLoading = false);
    }
  }

  @override
  void dispose() {
    _audioPlayer?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(hafazanFlowControllerProvider);
    _audioPlayer = ref.watch(hafazanAudioPlayerProvider);

    ref.listen<AsyncValue<HafazanFlowState>>(hafazanFlowControllerProvider, (
      prev,
      next,
    ) {
      final prevIndex = prev?.asData?.value.currentIndex;
      final nextIndex = next.asData?.value.currentIndex;
      final indexChanged =
          nextIndex != null && prevIndex != null && prevIndex != nextIndex;
      final justCompleted =
          prev?.asData?.value.completedSession == null &&
          next.asData?.value.completedSession != null;
      if (indexChanged || justCompleted) {
        ref.read(hafazanAudioPlayerProvider).stop().catchError((_) {});
        if (mounted) setState(() => _audioLoading = false);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hafazan'),
        leading: IconButton(
          onPressed: () => _confirmExit(context),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: flow,
          onRetry: () => ref.invalidate(hafazanFlowControllerProvider),
          data: (value) {
            final completed = value.completedSession;
            if (completed != null) {
              return _ResultView(
                accuracy: completed.accuracyScore ?? 0,
                xp: completed.xpEarned,
                repetitions: completed.repetitions,
                onDone: () {
                  ref.read(selectedMissionProvider.notifier).clear();
                  context.go(AppRoutes.murajaah);
                },
              );
            }

            final attempt = value.current;
            return HifzuPage(
              maxWidth: 820,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  HifzuSpacing.lg,
                  HifzuSpacing.md,
                  HifzuSpacing.lg,
                  HifzuSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(HifzuRadii.pill),
                      child: LinearProgressIndicator(
                        value:
                            (value.currentIndex + 1) / value.attempts.length,
                        minHeight: 8,
                        backgroundColor: HifzuPalette.softPurple,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          HifzuPalette.purple,
                        ),
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    Text(
                      '${value.mission.title} · ${value.currentIndex + 1}/${value.attempts.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: HifzuPalette.muted,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.lg),
                    Expanded(
                      child: HifzuCard(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: value.hideText
                                      ? const Text(
                                          'Baca daripada ingatan',
                                          key: ValueKey(true),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: HifzuPalette.muted,
                                          ),
                                        )
                                      : QuranText(
                                          attempt.ayah.text,
                                          key: const ValueKey(false),
                                          textAlign: TextAlign.center,
                                        ),
                                ),
                                if (!value.hideText &&
                                    attempt.ayah.translation != null) ...[
                                  const SizedBox(height: HifzuSpacing.lg),
                                  Text(
                                    attempt.ayah.translation!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: HifzuPalette.muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.lg),
                    OutlinedButton.icon(
                      onPressed: _audioLoading
                          ? null
                          : () => _listen(attempt.ayah.audioUrl),
                      icon: _audioLoading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.volume_up_rounded),
                      label: const Text('Dengar'),
                    ),
                    const SizedBox(height: HifzuSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () => _openCurrentAyahCheck(value),
                      icon: const Icon(Icons.mic_none_rounded),
                      label: const Text('Semak Bacaan'),
                    ),
                    const SizedBox(height: HifzuSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () {
                              ref
                                  .read(hafazanFlowControllerProvider.notifier)
                                  .repeat();
                              _listen(attempt.ayah.audioUrl);
                            },
                            icon: const Icon(Icons.replay, size: 16),
                            label: Text(
                              'Ulang · ${attempt.repetitions}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () => ref
                                .read(hafazanFlowControllerProvider.notifier)
                                .toggleText(),
                            icon: Icon(
                              value.hideText
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              size: 16,
                            ),
                            label: Text(
                              value.hideText
                                  ? 'Tunjukkan ayat'
                                  : 'Sembunyikan ayat',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: HifzuSpacing.xl),
                    const Text(
                      'Bagaimana hafalan anda?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: HifzuPalette.ink,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: attempt.recalled == false
                              ? FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: HifzuPalette.danger,
                                  ),
                                  onPressed: () => ref
                                      .read(
                                        hafazanFlowControllerProvider.notifier,
                                      )
                                      .markRecall(false),
                                  child: const Text('Perlu latihan'),
                                )
                              : OutlinedButton(
                                  onPressed: () => ref
                                      .read(
                                        hafazanFlowControllerProvider.notifier,
                                      )
                                      .markRecall(false),
                                  child: const Text('Perlu latihan'),
                                ),
                        ),
                        const SizedBox(width: HifzuSpacing.md),
                        Expanded(
                          child: attempt.recalled == true
                              ? FilledButton(
                                  onPressed: () => ref
                                      .read(
                                        hafazanFlowControllerProvider.notifier,
                                      )
                                      .markRecall(true),
                                  child: const Text('Saya ingat'),
                                )
                              : OutlinedButton(
                                  onPressed: () => ref
                                      .read(
                                        hafazanFlowControllerProvider.notifier,
                                      )
                                      .markRecall(true),
                                  child: const Text('Saya ingat'),
                                ),
                        ),
                      ],
                    ),
                    if (attempt.recalled == null) ...[
                      const SizedBox(height: HifzuSpacing.xs),
                      const Text(
                        'Pilih tahap hafalan untuk teruskan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HifzuPalette.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: HifzuSpacing.md),
                    FilledButton(
                      onPressed: !value.canAdvance
                          ? null
                          : value.isLast
                          ? () => ref
                                .read(hafazanFlowControllerProvider.notifier)
                                .complete()
                          : () => ref
                                .read(hafazanFlowControllerProvider.notifier)
                                .next(),
                      child: Text(
                        value.isLast ? 'Selesai Hafazan' : 'Ayat seterusnya',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar daripada sesi?'),
        content: const Text('Kemajuan sesi ini akan disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Teruskan sesi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) {
      ref.read(selectedMissionProvider.notifier).clear();
      context.go(AppRoutes.missions);
      ref.invalidate(hafazanFlowControllerProvider);
    }
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.accuracy,
    required this.xp,
    required this.repetitions,
    required this.onDone,
  });

  final double accuracy;
  final int xp;
  final int repetitions;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return HifzuPage(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HifzuSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HifzuHeroCard(
              padding: const EdgeInsets.all(HifzuSpacing.xl),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(HifzuRadii.lg),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: HifzuSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sesi selesai',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: HifzuSpacing.xs),
                        const Text(
                          'Ayat anda telah dikemas kini dalam Senarai Hafalan.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            HifzuCard(
              child: Row(
                children: [
                  Expanded(
                    child: HifzuResultStat(
                      boldText: '${accuracy.toStringAsFixed(0)}%',
                      mutedText: ' ketepatan',
                    ),
                  ),
                  Expanded(
                    child: HifzuResultStat(
                      boldText: '$repetitions',
                      mutedText: ' ulangan',
                    ),
                  ),
                  Expanded(
                    child: HifzuResultStat(boldText: '+$xp', mutedText: ' XP'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            FilledButton.icon(
              onPressed: onDone,
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('Lihat Senarai Hafalan'),
            ),
          ],
        ),
      ),
    );
  }
}
