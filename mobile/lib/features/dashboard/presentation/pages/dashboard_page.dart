import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildProvider);
    final child = ref.watch(selectedChildDataProvider);

    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        backgroundColor: HifzuPalette.cream,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: HifzuSpacing.lg,
        title: Row(
          children: [
            const HifzuLogo.compact(height: 28),
            const Spacer(),
            _ChildSwitcherButton(
              name: child?.name,
              onTap: () => showChildPickerSheet(context, ref),
            ),
          ],
        ),
      ),
      body: childId == null
          ? const Center(child: CircularProgressIndicator())
          : _DashboardContent(childId: childId),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardProvider(childId)).asData?.value;
    final missionAsync = ref.watch(activeMissionProvider(childId));
    final bankEntries =
        ref.watch(bankEntriesProvider(childId)).asData?.value ?? const [];

    return HifzuPage(
      child: ListView(
        padding: HifzuPageInsets.list,
        children: [
          _PrimaryMissionSection(
            missionAsync: missionAsync,
            bankEntries: bankEntries,
          ),
          if (summary != null) ...[
            const SizedBox(height: HifzuSpacing.lg),
            _StatsSection(summary: summary),
          ],
          const SizedBox(height: HifzuSpacing.lg),
          const _QuranBrowserSection(),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Primary mission section
// ──────────────────────────────────────────────────────────────────────────────

class _PrimaryMissionSection extends StatelessWidget {
  const _PrimaryMissionSection({
    required this.missionAsync,
    required this.bankEntries,
  });

  final AsyncValue<Mission?> missionAsync;
  final List<BankEntry> bankEntries;

  @override
  Widget build(BuildContext context) {
    return missionAsync.when(
      loading: () => const _SkeletonCard(),
      error: (_, _) => const SizedBox.shrink(),
      data: (mission) => mission != null
          ? _ActiveMissionCard(
              mission: mission,
              progress: _progressFor(mission, bankEntries),
            )
          : const _NoMissionCard(),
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

class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard({required this.mission, required this.progress});

  final Mission mission;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final target = mission.surahs.isEmpty ? null : mission.surahs.first;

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
                    const Text(
                      'MISI AKTIF',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: HifzuPalette.purple,
                        letterSpacing: 0.8,
                      ),
                    ),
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
                        'Ayah ${target.startAyah}–${target.endAyah} · '
                        '${target.endAyah - target.startAyah + 1} ayat',
                        style: const TextStyle(
                          color: HifzuPalette.muted,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.md),
          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(HifzuRadii.pill),
            backgroundColor: HifzuPalette.surfaceAlt,
            valueColor: const AlwaysStoppedAnimation(HifzuPalette.purple),
          ),
          const SizedBox(height: HifzuSpacing.xs),
          Text(
            '${(progress * 100).round()}% selesai',
            style: const TextStyle(color: HifzuPalette.muted, fontSize: 12),
          ),
          const SizedBox(height: HifzuSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.go(AppRoutes.missions),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Sambung Hafazan'),
          ),
        ],
      ),
    );
  }
}

class _NoMissionCard extends StatelessWidget {
  const _NoMissionCard();

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.xl),
      child: Column(
        children: [
          const Icon(Icons.flag_outlined, size: 40, color: HifzuPalette.muted),
          const SizedBox(height: HifzuSpacing.md),
          const Text(
            'Belum ada misi aktif',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: HifzuPalette.ink,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: HifzuSpacing.xs),
          const Text(
            'Cipta misi baharu untuk mula menghafaz hari ini.',
            style: TextStyle(color: HifzuPalette.muted, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: HifzuSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => context.go(AppRoutes.missions),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Cipta Misi Hafazan'),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Quran browser section
// ──────────────────────────────────────────────────────────────────────────────

class _QuranBrowserSection extends StatelessWidget {
  const _QuranBrowserSection();

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      onTap: () => context.push(AppRoutes.quran),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: HifzuPalette.softPurple,
              borderRadius: BorderRadius.circular(HifzuRadii.md),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: HifzuPalette.deepPurple,
            ),
          ),
          const SizedBox(width: HifzuSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Al-Quran',
                  style: TextStyle(
                    color: HifzuPalette.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: HifzuSpacing.xs),
                Text(
                  'Baca dan semak semua surah',
                  style: TextStyle(color: HifzuPalette.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.push(AppRoutes.quran),
            child: const Text('Buka Al-Quran'),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Insights section
// ──────────────────────────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InsightTile(
            value: '${summary.memorizedAyahs}',
            label: 'Ayat dihafal',
          ),
        ),
        const SizedBox(width: HifzuSpacing.sm),
        Expanded(
          child: _InsightTile(
            value: '${summary.dueMurajaah}',
            label: 'Murajaah hari ini',
          ),
        ),
        const SizedBox(width: HifzuSpacing.sm),
        Expanded(
          child: _InsightTile(
            value: '${summary.currentStreak}',
            label: 'Streak',
          ),
        ),
      ],
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: HifzuPalette.ink,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: HifzuPalette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: HifzuPalette.surfaceAlt,
              borderRadius: BorderRadius.circular(HifzuRadii.sm),
            ),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          Container(
            height: 12,
            width: 120,
            decoration: BoxDecoration(
              color: HifzuPalette.surfaceAlt,
              borderRadius: BorderRadius.circular(HifzuRadii.sm),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Child switcher button (AppBar title)
// ──────────────────────────────────────────────────────────────────────────────

class _ChildSwitcherButton extends StatelessWidget {
  const _ChildSwitcherButton({required this.name, required this.onTap});

  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HifzuRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.sm,
          vertical: HifzuSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name ?? 'Pelajar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: HifzuPalette.ink,
              ),
            ),
            const SizedBox(width: HifzuSpacing.xs),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: HifzuPalette.muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
