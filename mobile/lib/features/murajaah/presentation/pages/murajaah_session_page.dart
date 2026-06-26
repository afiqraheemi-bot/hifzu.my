import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_result_stat.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/murajaah/application/murajaah_providers.dart';

class MurajaahSessionPage extends ConsumerWidget {
  const MurajaahSessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(murajaahFlowControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Murajaah'),
        leading: IconButton(
          onPressed: () => context.go(AppRoutes.murajaah),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: flow,
          onRetry: () => ref.invalidate(murajaahFlowControllerProvider),
          data: (value) {
            if (value.completedSessions != null) {
              return _ResultView(
                accuracy: value.averageAccuracy,
                xp: value.totalXpEarned,
                repetitions: value.totalRepetitions,
                onDone: () {
                  ref.invalidate(murajaahFlowControllerProvider);
                  context.go(AppRoutes.murajaah);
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
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(murajaahFlowControllerProvider.notifier)
                        .toggleText(),
                    icon: Icon(
                      value.hideText ? Icons.visibility : Icons.visibility_off,
                    ),
                    label: Text(
                      value.hideText ? 'Tunjukkan ayat' : 'Sembunyikan ayat',
                    ),
                  ),
                  const SizedBox(height: HifzuSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () => ref
                        .read(murajaahFlowControllerProvider.notifier)
                        .repeat(),
                    icon: const Icon(Icons.replay),
                    label: Text('Ulang · ${attempt.repetitions}'),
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
                                    .read(murajaahFlowControllerProvider.notifier)
                                    .markRecall(false),
                                child: const Text('Perlu latihan'),
                              )
                            : OutlinedButton(
                                onPressed: () => ref
                                    .read(murajaahFlowControllerProvider.notifier)
                                    .markRecall(false),
                                child: const Text('Perlu latihan'),
                              ),
                      ),
                      const SizedBox(width: HifzuSpacing.md),
                      Expanded(
                        child: attempt.recalled == true
                            ? FilledButton(
                                onPressed: () => ref
                                    .read(murajaahFlowControllerProvider.notifier)
                                    .markRecall(true),
                                child: const Text('Saya ingat'),
                              )
                            : OutlinedButton(
                                onPressed: () => ref
                                    .read(murajaahFlowControllerProvider.notifier)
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
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: HifzuSpacing.md),
                  FilledButton(
                    onPressed: !value.canAdvance
                        ? null
                        : value.isLast
                        ? () {
                            ref.read(pilotAnalyticsProvider).logEvent(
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
                    child: Text(
                      value.isLast ? 'Selesai semakan' : 'Ayat seterusnya',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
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
    return Padding(
      padding: const EdgeInsets.all(HifzuSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: HifzuPalette.successSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 52,
                color: HifzuPalette.success,
              ),
            ),
          ),
          const SizedBox(height: HifzuSpacing.xl),
          Text(
            'Semakan selesai',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: HifzuPalette.ink,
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
                Expanded(
                  child: HifzuResultStat(boldText: '+$xp', mutedText: ' XP'),
                ),
              ],
            ),
          ),
          const SizedBox(height: HifzuSpacing.xxl),
          FilledButton(onPressed: onDone, child: const Text('Selesai')),
        ],
      ),
    );
  }
}
