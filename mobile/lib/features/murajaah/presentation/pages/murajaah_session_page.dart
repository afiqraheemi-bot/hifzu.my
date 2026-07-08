import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/feature_flags.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_result_stat.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_result.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_sheet.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:hifzu_mobile/features/murajaah/application/murajaah_providers.dart';

class MurajaahSessionPage extends ConsumerStatefulWidget {
  const MurajaahSessionPage({
    this.liveRecitationEnabled = FeatureFlags.liveRecitation,
    super.key,
  });

  final bool liveRecitationEnabled;

  @override
  ConsumerState<MurajaahSessionPage> createState() =>
      _MurajaahSessionPageState();
}

class _MurajaahSessionPageState extends ConsumerState<MurajaahSessionPage> {
  Future<void> _confirmExit() async {
    final flow = ref.read(murajaahFlowControllerProvider);
    if (flow.asData?.value.completedSessions != null) {
      ref.invalidate(murajaahFlowControllerProvider);
      context.go(AppRoutes.dashboard);
      return;
    }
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
    if (leave == true && mounted) {
      ref.invalidate(murajaahFlowControllerProvider);
      context.go(AppRoutes.dashboard);
    }
  }

  Future<void> _openSemakBacaan(MurajaahAttemptDraft attempt) async {
    final entry = attempt.entry;

    if (widget.liveRecitationEnabled) {
      final result = await context.push<String>(
        AppRoutes.liveRecitation,
        extra: <String, dynamic>{
          'targetText': entry.ayahText,
          'surahName': entry.surahName,
          'ayahNumber': entry.ayahNumber,
          'mode': LiveRecitationMode.murajaah.name,
        },
      );
      if (!mounted) return;
      if (result == LiveRecitationPage.batchFallbackResult) {
        _openBatchSemakBacaan(attempt);
      } else if (result != null && result.startsWith('accuracy:')) {
        final accuracy =
            int.tryParse(result.substring('accuracy:'.length)) ?? 0;
        if (accuracy >= 75) {
          ref.read(murajaahFlowControllerProvider.notifier).markRecall(true);
        }
        // accuracy < 75: leave the decision to the user via manual recall buttons
      }
      return;
    }

    _openBatchSemakBacaan(attempt);
  }

  void _openBatchSemakBacaan(MurajaahAttemptDraft attempt) {
    final entry = attempt.entry;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SemakBacaanSheet(
        title: 'Semak Bacaan',
        contextCard: HifzuCard.soft(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.surahName,
                style: const TextStyle(
                  color: HifzuPalette.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Ayah ${entry.ayahNumber}',
                style: const TextStyle(color: HifzuPalette.muted),
              ),
              const SizedBox(height: HifzuSpacing.md),
              QuranText(entry.ayahText, size: QuranTextSize.preview),
            ],
          ),
        ),
        targetText: entry.ayahText,
        targetAyahs: [
          RecitationTargetAyah(ayah: entry.ayahNumber, text: entry.ayahText),
        ],
        resultBuilder: (assessment) => _MurajaahAssessmentRecall(
          assessment: assessment,
          onRecall: (recalled) => ref
              .read(murajaahFlowControllerProvider.notifier)
              .markRecall(recalled),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(murajaahFlowControllerProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Murajaah'),
          leading: IconButton(
            tooltip: 'Keluar',
            onPressed: _confirmExit,
            icon: const Icon(Icons.close),
          ),
        ),
        body: SafeArea(
          child: flow.when(
            loading: () => const Center(child: HifzuLoadingIndicator()),
            error: (error, _) => HifzuEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Sesi murajaah tidak dapat dimuatkan',
              body: _friendlyError(error),
              ctaLabel: 'Cuba semula',
              onCtaPressed: () =>
                  ref.invalidate(murajaahFlowControllerProvider),
            ),
            data: (value) {
              if (value.completedSessions != null) {
                return _ResultView(
                  accuracy: value.averageAccuracy,
                  repetitions: value.totalRepetitions,
                  onDone: () {
                    ref.invalidate(murajaahFlowControllerProvider);
                    context.go(AppRoutes.dashboard);
                  },
                );
              }

              final attempt = value.current;
              final entry = attempt.entry;
              return Padding(
                padding: const EdgeInsets.all(HifzuSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(HifzuRadii.pill),
                      child: LinearProgressIndicator(
                        value: (value.currentIndex + 1) / value.attempts.length,
                        minHeight: 8,
                        backgroundColor: HifzuPalette.softPurple,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          HifzuPalette.purple,
                        ),
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    Text(
                      '${entry.surahName} · ${value.currentIndex + 1}/${value.attempts.length}',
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
                                          entry.ayahText,
                                          key: const ValueKey(false),
                                          textAlign: TextAlign.center,
                                        ),
                                ),
                                if (!value.hideText &&
                                    entry.translation != null) ...[
                                  const SizedBox(height: HifzuSpacing.lg),
                                  Text(
                                    entry.translation!,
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
                    HifzuButton.outline(
                      label: value.hideText
                          ? 'Tunjukkan ayat'
                          : 'Sembunyikan ayat',
                      icon: Icon(
                        value.hideText
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      semanticLabel: value.hideText
                          ? 'Tunjukkan teks ayat'
                          : 'Sembunyikan teks ayat',
                      onPressed: () => ref
                          .read(murajaahFlowControllerProvider.notifier)
                          .toggleText(),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    HifzuButton.outline(
                      label: 'Ulang · ${attempt.repetitions}',
                      icon: const Icon(Icons.replay),
                      semanticLabel:
                          'Ulang ayat, ${attempt.repetitions} kali ulangan',
                      onPressed: () => ref
                          .read(murajaahFlowControllerProvider.notifier)
                          .repeat(),
                    ),
                    const SizedBox(height: HifzuSpacing.xl),
                    HifzuButton.primary(
                      label: 'Semak Bacaan',
                      icon: const Icon(Icons.mic_none_rounded),
                      semanticLabel: 'Semak bacaan menggunakan AI',
                      onPressed: () => _openSemakBacaan(attempt),
                    ),
                    const SizedBox(height: HifzuSpacing.lg),
                    const HifzuSectionHeader(
                      title: 'Tanda manual',
                      subtitle:
                          'Gunakan pilihan ini jika anda mahu menanda hafalan sendiri.',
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
                            semanticLabel: 'Tanda manual sebagai belum ingat',
                            onPressed: () => ref
                                .read(murajaahFlowControllerProvider.notifier)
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
                            semanticLabel: 'Tanda manual sebagai saya ingat',
                            onPressed: () => ref
                                .read(murajaahFlowControllerProvider.notifier)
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
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: HifzuSpacing.md),
                    HifzuButton.primary(
                      label: value.isLast
                          ? 'Selesai semakan'
                          : 'Ayat seterusnya',
                      semanticLabel: value.isLast
                          ? 'Selesai sesi murajaah'
                          : 'Pergi ke ayat seterusnya',
                      onPressed: !value.canAdvance
                          ? null
                          : value.isLast
                          ? () {
                              ref
                                  .read(pilotAnalyticsProvider)
                                  .logEvent(
                                    PilotEvent.murajaahSessionCompleted,
                                    properties: {
                                      'total_ayahs': value.attempts.length,
                                    },
                                  );
                              ref
                                  .read(murajaahFlowControllerProvider.notifier)
                                  .complete();
                            }
                          : () => ref
                                .read(murajaahFlowControllerProvider.notifier)
                                .next(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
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
    return Padding(
      padding: const EdgeInsets.all(HifzuSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HifzuCard.soft(
            child: Column(
              children: [
                const HifzuBadge(
                  label: 'Selesai',
                  tone: HifzuBadgeTone.success,
                  icon: Icons.check_circle_rounded,
                  semanticLabel: 'Sesi murajaah selesai',
                ),
                const SizedBox(height: HifzuSpacing.lg),
                Text(
                  'Semakan selesai',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: HifzuPalette.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HifzuSpacing.xxl),
          HifzuCard(
            child: Row(
              children: [
                Expanded(
                  child: HifzuResultStat(
                    boldText: '${accuracy.toStringAsFixed(0)}%',
                    mutedText: ' penilaian',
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
          const SizedBox(height: HifzuSpacing.xxl),
          HifzuButton.primary(
            label: 'Selesai',
            onPressed: onDone,
            semanticLabel: 'Tutup sesi murajaah',
          ),
        ],
      ),
    );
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

class _MurajaahAssessmentRecall extends StatelessWidget {
  const _MurajaahAssessmentRecall({
    required this.assessment,
    required this.onRecall,
  });

  final RecitationAssessment assessment;
  final void Function(bool recalled) onRecall;

  @override
  Widget build(BuildContext context) {
    final score = assessment.accuracyScore;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SemakBacaanResult(assessment: assessment, showAyahBreakdown: false),
        const SizedBox(height: HifzuSpacing.lg),
        HifzuCard.soft(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HifzuSectionHeader(
                title: 'Rekod hafalan anda',
                subtitle:
                    'Gunakan keputusan ini sebagai panduan untuk menanda hafalan.',
              ),
              const SizedBox(height: HifzuSpacing.sm),
              HifzuBadge(
                label: score >= 75
                    ? 'Cadangan: ingat'
                    : score >= 50
                    ? 'Semak semula'
                    : 'Cadangan: belum ingat',
                tone: score >= 75
                    ? HifzuBadgeTone.success
                    : score >= 50
                    ? HifzuBadgeTone.warning
                    : HifzuBadgeTone.danger,
              ),
              const SizedBox(height: HifzuSpacing.xs),
              Text(
                score >= 75
                    ? 'Skor ≥75% — cadangan: ingat.'
                    : score >= 50
                    ? 'Skor 50–74% — semak semula sebelum teruskan.'
                    : 'Skor <50% — cadangan: belum ingat.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: HifzuPalette.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: HifzuSpacing.md),
        Row(
          children: [
            Expanded(
              child: HifzuButton.outline(
                label: 'Belum ingat',
                semanticLabel: 'Rekod hafalan sebagai belum ingat',
                onPressed: () {
                  onRecall(false);
                  Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(width: HifzuSpacing.md),
            Expanded(
              child: HifzuButton.primary(
                label: 'Saya ingat',
                semanticLabel: 'Rekod hafalan sebagai saya ingat',
                onPressed: () {
                  onRecall(true);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
