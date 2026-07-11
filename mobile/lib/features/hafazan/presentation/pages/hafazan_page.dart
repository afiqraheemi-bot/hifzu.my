import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_result_stat.dart';
import 'package:hifzu_mobile/core/widgets/learning_session_header.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_args.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:just_audio/just_audio.dart';

class HafazanPage extends ConsumerStatefulWidget {
  const HafazanPage({super.key});

  @override
  ConsumerState<HafazanPage> createState() => _HafazanPageState();
}

class _HafazanPageState extends ConsumerState<HafazanPage> {
  bool _audioLoading = false;
  bool _allowPop = false;
  AudioPlayer? _audioPlayer;

  Future<void> _openCurrentAyahCheck(HafazanFlowState value) async {
    final target = value.mission.surahs.isEmpty
        ? null
        : value.mission.surahs.first;
    final ayah = value.current.ayah;
    final result = await context.push<String>(
      AppRoutes.liveRecitation,
      extra: LiveRecitationArgs(
        targetText: ayah.text,
        surahNumber: target?.surahNumber,
        surahName: target?.name ?? 'Surah',
        ayahNumber: ayah.number,
        hasNextAyah: !value.isLast,
      ),
    );
    if (!mounted || result == null) {
      return;
    }

    final notifier = ref.read(hafazanFlowControllerProvider.notifier);
    if (result.startsWith(LiveRecitationPage.nextResultPrefix)) {
      final accuracy = int.tryParse(
        result.substring(LiveRecitationPage.nextResultPrefix.length),
      );
      notifier.markRecall((accuracy ?? 0) >= 75);
      notifier.next();
      return;
    }

    if (result.startsWith('accuracy:')) {
      final accuracy = int.tryParse(result.substring('accuracy:'.length));
      notifier.markRecall((accuracy ?? 0) >= 75);
    }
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

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hafazan'),
          leading: IconButton(
            tooltip: 'Keluar',
            onPressed: () => _confirmExit(context),
            icon: const Icon(Icons.close),
          ),
          actions: [HifzuHomeButton(onPressed: () => _confirmExit(context))],
        ),
        body: SafeArea(
          child: flow.when(
            loading: () => const Center(child: HifzuLoadingIndicator()),
            error: (error, _) => HifzuPage(
              child: HifzuEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Sesi tidak dapat dimuatkan',
                body: _friendlyError(error),
                ctaLabel: 'Cuba semula',
                onCtaPressed: () =>
                    ref.invalidate(hafazanFlowControllerProvider),
              ),
            ),
            data: (value) {
              final completed = value.completedSession;
              if (completed != null) {
                return _ResultView(
                  accuracy: completed.accuracyScore ?? 0,
                  repetitions: completed.repetitions,
                  onDone: () {
                    ref.read(selectedMissionProvider.notifier).clear();
                    goHome(context);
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
                      LearningSessionHeader(
                        mode: 'Hafazan',
                        title: value.mission.title,
                        subtitle:
                            'Ayat ${value.currentIndex + 1} daripada ${value.attempts.length}',
                        progress:
                            (value.currentIndex + 1) / value.attempts.length,
                        icon: Icons.auto_stories_rounded,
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
                      HifzuButton.primary(
                        label: 'Semak Bacaan',
                        icon: const Icon(Icons.mic_none_rounded),
                        onPressed: () => _openCurrentAyahCheck(value),
                      ),
                      const SizedBox(height: HifzuSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: HifzuButton.outline(
                              label: 'Dengar',
                              icon: _audioLoading
                                  ? const HifzuLoadingIndicator(size: 18)
                                  : const Icon(Icons.volume_up_rounded),
                              onPressed: _audioLoading
                                  ? null
                                  : () => _listen(attempt.ayah.audioUrl),
                            ),
                          ),
                          const SizedBox(width: HifzuSpacing.sm),
                          Expanded(
                            child: HifzuButton.ghost(
                              label: 'Ulang · ${attempt.repetitions}',
                              icon: const Icon(Icons.replay),
                              onPressed: () {
                                ref
                                    .read(
                                      hafazanFlowControllerProvider.notifier,
                                    )
                                    .repeat();
                                _listen(attempt.ayah.audioUrl);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: HifzuSpacing.sm),
                      HifzuButton.ghost(
                        label: value.hideText
                            ? 'Tunjukkan ayat'
                            : 'Sembunyikan ayat',
                        icon: Icon(
                          value.hideText
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () => ref
                            .read(hafazanFlowControllerProvider.notifier)
                            .toggleText(),
                      ),
                      const SizedBox(height: HifzuSpacing.xl),
                      const Center(
                        child: HifzuSectionHeader(
                          title: 'Bagaimana hafalan anda?',
                        ),
                      ),
                      const SizedBox(height: HifzuSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: HifzuButton(
                              label: 'Belum ingat',
                              variant: attempt.recalled == false
                                  ? HifzuButtonVariant.danger
                                  : HifzuButtonVariant.outline,
                              onPressed: () => ref
                                  .read(hafazanFlowControllerProvider.notifier)
                                  .markRecall(false),
                            ),
                          ),
                          const SizedBox(width: HifzuSpacing.md),
                          Expanded(
                            child: HifzuButton(
                              label: 'Saya ingat',
                              variant: attempt.recalled == true
                                  ? HifzuButtonVariant.primary
                                  : HifzuButtonVariant.outline,
                              onPressed: () => ref
                                  .read(hafazanFlowControllerProvider.notifier)
                                  .markRecall(true),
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
                      HifzuButton.primary(
                        label: value.isLast
                            ? 'Selesai Hafazan'
                            : 'Ayat seterusnya',
                        onPressed: !value.canAdvance
                            ? null
                            : value.isLast
                            ? () => ref
                                  .read(hafazanFlowControllerProvider.notifier)
                                  .complete()
                            : () => ref
                                  .read(hafazanFlowControllerProvider.notifier)
                                  .next(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showHifzuDialog<bool>(
      context: context,
      dialog: HifzuDialog(
        title: 'Keluar daripada sesi?',
        body: 'Kemajuan sesi ini akan disimpan.',
        confirmLabel: 'Keluar',
        onConfirm: () => Navigator.pop(context, true),
        cancelLabel: 'Teruskan sesi',
        onCancel: () => Navigator.pop(context, false),
        tone: HifzuDialogTone.warning,
      ),
    );
    if (leave == true && context.mounted) {
      ref.read(selectedMissionProvider.notifier).clear();
      ref.invalidate(hafazanFlowControllerProvider);
      setState(() => _allowPop = true);
      await Future<void>.delayed(Duration.zero);
      if (!context.mounted) return;
      popOrGo(context, AppRoutes.dashboard);
    }
  }
}

String _friendlyError(Object error) {
  final raw = error.toString();
  if (raw.contains('DioException') ||
      raw.contains('SocketException') ||
      raw.startsWith('Exception:')) {
    return 'Ralat berlaku. Sila cuba semula.';
  }
  return raw;
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.accuracy,
    required this.repetitions,
    required this.onDone,
  });

  final double accuracy;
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
            HifzuCard.hero(
              padding: const EdgeInsets.all(HifzuSpacing.xl),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: HifzuPalette.surface.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(HifzuRadii.lg),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 38,
                      color: HifzuPalette.surface,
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
                                color: HifzuPalette.surface,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: HifzuSpacing.xs),
                        const Text(
                          'Ayat anda telah dikemas kini dalam Senarai Hafalan.',
                          style: TextStyle(color: HifzuPalette.surfaceAlt),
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
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.lg),
            HifzuButton.primary(
              label: 'Selesai',
              onPressed: onDone,
              icon: const Icon(Icons.menu_book_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
