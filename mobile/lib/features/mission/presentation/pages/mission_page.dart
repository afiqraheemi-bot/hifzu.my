import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_empty_state.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';

class MissionPage extends ConsumerWidget {
  const MissionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hafazan'),
        actions: const [HifzuHomeButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: childId == null
            ? null
            : () => context.push(AppRoutes.createMission),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Misi Baharu'),
        shape: const StadiumBorder(),
        extendedIconLabelSpacing: 12,
        elevation: 4,
        highlightElevation: 6,
      ),
      body: childId == null
          ? const Center(child: Text('Pilih pelajar dahulu.'))
          : AsyncValueView(
              value: ref.watch(missionsProvider(childId)),
              onRetry: () => ref.invalidate(missionsProvider(childId)),
              data: (missions) => AsyncValueView(
                value: ref.watch(bankEntriesProvider(childId)),
                onRetry: () => ref.invalidate(bankEntriesProvider(childId)),
                data: (entries) => _MissionList(
                  missions: missions,
                  entries: entries,
                  onStart: (mission) {
                    ref.read(selectedMissionProvider.notifier).select(mission);
                    ref.invalidate(hafazanFlowControllerProvider);
                    context.push(AppRoutes.hafazan);
                  },
                ),
              ),
            ),
    );
  }
}

class _MissionList extends StatelessWidget {
  const _MissionList({
    required this.missions,
    required this.entries,
    required this.onStart,
  });

  final List<Mission> missions;
  final List<BankEntry> entries;
  final ValueChanged<Mission> onStart;

  @override
  Widget build(BuildContext context) {
    final active = missions
        .where((mission) => mission.status == 'active')
        .toList();

    if (active.isEmpty) {
      return const HifzuEmptyState(
        icon: Icons.flag_outlined,
        title: 'Belum ada misi hafazan aktif',
        message: 'Tetapkan surah dan julat ayat untuk memulakan hafazan.',
      );
    }

    return HifzuPage(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          HifzuSpacing.lg,
          HifzuSpacing.md,
          HifzuSpacing.lg,
          96,
        ),
        itemCount: active.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: HifzuSpacing.md),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: HifzuSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Misi hafazan aktif',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${active.length} sasaran hafazan sedang berjalan',
                          style: const TextStyle(color: HifzuPalette.muted),
                        ),
                      ],
                    ),
                  ),
                  HifzuStatusPill(label: '${active.length} aktif'),
                ],
              ),
            );
          }

          final mission = active[index - 1];
          final progress = _progressFor(mission, entries);
          return _MissionCard(
            mission: mission,
            progress: progress,
            onStart: () => onStart(mission),
          );
        },
      ),
    );
  }

  double _progressFor(Mission mission, List<BankEntry> entries) {
    if (mission.surahs.isEmpty) return 0;
    final target = mission.surahs.first;
    final total = target.endAyah - target.startAyah + 1;
    final memorized = entries
        .where(
          (entry) =>
              entry.surahId == target.surahId &&
              entry.ayahNumber >= target.startAyah &&
              entry.ayahNumber <= target.endAyah &&
              (entry.status == 'memorized' || entry.status == 'mastered'),
        )
        .length;
    return total == 0 ? 0 : memorized / total;
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.mission,
    required this.progress,
    required this.onStart,
  });

  final Mission mission;
  final double progress;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final target = mission.surahs.isEmpty ? null : mission.surahs.first;
    final percent = (progress * 100).round();

    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: HifzuPalette.softPurple,
                  borderRadius: BorderRadius.circular(HifzuRadii.md),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: HifzuPalette.purple,
                ),
              ),
              const SizedBox(width: HifzuSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      target?.name ?? mission.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: HifzuPalette.ink,
                      ),
                    ),
                    if (target != null)
                      Text(
                        'Ayah ${target.startAyah}-${target.endAyah}',
                        style: const TextStyle(color: HifzuPalette.muted),
                      ),
                  ],
                ),
              ),
              if (mission.dueDate != null)
                HifzuStatusPill(label: _formatDate(mission.dueDate!)),
            ],
          ),
          const SizedBox(height: HifzuSpacing.lg),
          Row(
            children: [
              const Text(
                'Kemajuan',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: HifzuPalette.deepPurple,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(HifzuRadii.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: HifzuPalette.softPurple,
              color: HifzuPalette.purple,
            ),
          ),
          const SizedBox(height: HifzuSpacing.lg),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(progress > 0 ? 'Sambung hafazan' : 'Mulakan hafazan'),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}';
}
