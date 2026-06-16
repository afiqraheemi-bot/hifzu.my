import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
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
        title: _ChildSwitcherButton(
          name: child?.name,
          onTap: () => showChildPickerSheet(context, ref),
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
    final user = ref.watch(authControllerProvider).asData?.value.user;
    final child = ref.watch(selectedChildDataProvider);
    final summary = ref.watch(dashboardProvider(childId)).asData?.value;
    final missionAsync = ref.watch(activeMissionProvider(childId));
    final surahsAsync = ref.watch(surahsProvider);

    return HifzuPage(
      child: ListView(
        padding: HifzuPageInsets.list,
        children: [
          _WelcomeHeroCard(user: user, child: child, summary: summary),
          const SizedBox(height: HifzuSpacing.xl),
          _TodayMissionSection(missionAsync: missionAsync),
          const SizedBox(height: HifzuSpacing.xl),
          _QuickActionsSection(
            onSwitchChild: () => showChildPickerSheet(context, ref),
          ),
          const SizedBox(height: HifzuSpacing.xl),
          _QuranBrowserSection(surahsAsync: surahsAsync),
          if (summary != null) ...[
            const SizedBox(height: HifzuSpacing.xl),
            _InsightsSection(summary: summary),
          ],
          const SizedBox(height: HifzuSpacing.xl),
          const _MotivationCard(),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Welcome hero card
// ──────────────────────────────────────────────────────────────────────────────

class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard({
    required this.user,
    required this.child,
    required this.summary,
  });

  final AuthUser? user;
  final Child? child;
  final DashboardSummary? summary;

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Tengahari';
    return 'Selamat Petang';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = user?.name.split(' ').first ?? 'Ibu Bapa';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.all(Radius.circular(HifzuRadii.xl)),
      ),
      padding: const EdgeInsets.all(HifzuSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
                child: Text(
                  firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: HifzuSpacing.sm),
              Text(
                '${_greeting()}, $firstName',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.md),
          Text(
            child != null
                ? '${child!.name} sedang\nmenghafaz hari ini!'
                : 'Selamat datang ke\nHIFZU!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (summary != null) ...[
            const SizedBox(height: HifzuSpacing.xl),
            Wrap(
              spacing: HifzuSpacing.sm,
              runSpacing: HifzuSpacing.xs,
              children: [
                _StatChip(
                  icon: Icons.local_fire_department_rounded,
                  label: '${summary!.currentStreak} hari',
                ),
                _StatChip(
                  icon: Icons.bolt_rounded,
                  label: '${summary!.totalXp} XP',
                ),
                _StatChip(
                  icon: Icons.menu_book_rounded,
                  label: '${summary!.memorizedAyahs} ayat',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.sm,
        vertical: HifzuSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(HifzuRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: HifzuSpacing.xs),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Today's mission section
// ──────────────────────────────────────────────────────────────────────────────

class _TodayMissionSection extends StatelessWidget {
  const _TodayMissionSection({required this.missionAsync});

  final AsyncValue<Mission?> missionAsync;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: 'Hafazan Hari Ini',
          icon: Icons.flag_rounded,
        ),
        const SizedBox(height: HifzuSpacing.md),
        missionAsync.when(
          loading: () => const _SkeletonCard(),
          error: (_, _) => const SizedBox.shrink(),
          data: (mission) => mission != null
              ? _ActiveMissionCard(mission: mission)
              : const _NoMissionCard(),
        ),
      ],
    );
  }
}

class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard({required this.mission});

  final Mission mission;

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
          const SizedBox(height: HifzuSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.go(AppRoutes.missions),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Teruskan Hafazan'),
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
          const Icon(
            Icons.flag_outlined,
            size: 40,
            color: HifzuPalette.muted,
          ),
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
            label: const Text('Cipta Misi Baharu'),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Quick actions
// ──────────────────────────────────────────────────────────────────────────────

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({required this.onSwitchChild});

  final VoidCallback onSwitchChild;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: 'Akses Pantas',
          icon: Icons.grid_view_rounded,
        ),
        const SizedBox(height: HifzuSpacing.md),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.menu_book_rounded,
                label: 'Al-Quran',
                color: HifzuPalette.teal,
                background: const Color(0xFFE5FAF8),
                onTap: () => context.go(AppRoutes.quran),
              ),
            ),
            const SizedBox(width: HifzuSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.replay_rounded,
                label: 'Semak',
                color: HifzuPalette.purple,
                background: HifzuPalette.softPurple,
                onTap: () => context.go(AppRoutes.murajaah),
              ),
            ),
            const SizedBox(width: HifzuSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.bookmark_added_rounded,
                label: 'Hafalan',
                color: HifzuPalette.success,
                background: HifzuPalette.successSoft,
                onTap: () => context.go(AppRoutes.murajaah),
              ),
            ),
            const SizedBox(width: HifzuSpacing.sm),
            Expanded(
              child: _QuickAction(
                icon: Icons.switch_account_outlined,
                label: 'Tukar Anak',
                color: HifzuPalette.warning,
                background: HifzuPalette.warningSoft,
                onTap: onSwitchChild,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: HifzuSpacing.lg,
          horizontal: HifzuSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(HifzuRadii.lg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: HifzuSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Quran browser section
// ──────────────────────────────────────────────────────────────────────────────

class _QuranBrowserSection extends StatelessWidget {
  const _QuranBrowserSection({required this.surahsAsync});

  final AsyncValue<List<Surah>> surahsAsync;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: _SectionHeader(
                title: 'Al-Quran',
                icon: Icons.menu_book_rounded,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.quran),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: HifzuSpacing.sm),
        GestureDetector(
          onTap: () => context.go(AppRoutes.quran),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: HifzuSpacing.lg,
              vertical: HifzuSpacing.md,
            ),
            decoration: BoxDecoration(
              color: HifzuPalette.surfaceAlt,
              borderRadius: BorderRadius.circular(HifzuRadii.pill),
              border: Border.all(color: HifzuPalette.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.search_rounded, color: HifzuPalette.muted, size: 18),
                SizedBox(width: HifzuSpacing.sm),
                Text(
                  'Cari surah...',
                  style: TextStyle(color: HifzuPalette.muted, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HifzuSpacing.sm),
        surahsAsync.when(
          loading: () => const _SkeletonCard(),
          error: (_, _) => const SizedBox.shrink(),
          data: (surahs) {
            // Show last 6 surahs (short, commonly memorized by beginners).
            final shorts = surahs.length > 6
                ? surahs.sublist(surahs.length - 6).reversed.toList()
                : List<Surah>.from(surahs.reversed);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HifzuCard(
                  padding: const EdgeInsets.symmetric(vertical: HifzuSpacing.sm),
                  child: Column(
                    children: [
                      for (int i = 0; i < shorts.length; i++) ...[
                        _SurahRow(surah: shorts[i]),
                        if (i < shorts.length - 1)
                          const Divider(
                            height: 1,
                            indent: HifzuSpacing.lg,
                            endIndent: HifzuSpacing.lg,
                            color: HifzuPalette.border,
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: HifzuSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => context.go(AppRoutes.quran),
                  icon: const Icon(Icons.library_books_rounded, size: 18),
                  label: const Text('Lihat semua 114 surah'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(AppRoutes.quran),
      borderRadius: BorderRadius.circular(HifzuRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: HifzuSpacing.sm,
          horizontal: HifzuSpacing.lg,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: HifzuPalette.softPurple,
                borderRadius: BorderRadius.circular(HifzuRadii.sm),
              ),
              alignment: Alignment.center,
              child: Text(
                '${surah.number}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: HifzuPalette.purple,
                ),
              ),
            ),
            const SizedBox(width: HifzuSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: HifzuPalette.ink,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${surah.ayahCount} ayat',
                    style: const TextStyle(
                      color: HifzuPalette.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              surah.nameArabic,
              style: const TextStyle(
                fontSize: 16,
                color: HifzuPalette.muted,
                fontWeight: FontWeight.w500,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Insights section
// ──────────────────────────────────────────────────────────────────────────────

class _InsightsSection extends StatelessWidget {
  const _InsightsSection({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: 'Ringkasan',
          icon: Icons.insights_rounded,
        ),
        const SizedBox(height: HifzuSpacing.md),
        Row(
          children: [
            Expanded(
              child: _InsightTile(
                icon: Icons.menu_book_rounded,
                value: '${summary.memorizedAyahs}',
                label: 'Ayat dihafal',
                color: HifzuPalette.success,
                background: HifzuPalette.successSoft,
              ),
            ),
            const SizedBox(width: HifzuSpacing.md),
            Expanded(
              child: _InsightTile(
                icon: Icons.replay_rounded,
                value: '${summary.dueMurajaah}',
                label: 'Perlu ulang',
                color: HifzuPalette.purple,
                background: HifzuPalette.softPurple,
              ),
            ),
            const SizedBox(width: HifzuSpacing.md),
            Expanded(
              child: _InsightTile(
                icon: Icons.local_fire_department_rounded,
                value: '${summary.currentStreak}',
                label: 'Hari berturut',
                color: HifzuPalette.danger,
                background: HifzuPalette.dangerSoft,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(HifzuRadii.sm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: HifzuSpacing.sm),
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

// ──────────────────────────────────────────────────────────────────────────────
// Motivation card
// ──────────────────────────────────────────────────────────────────────────────

class _MotivationCard extends StatelessWidget {
  const _MotivationCard();

  static const _quotes = [
    '"Sebaik-baik kamu adalah yang mempelajari Al-Quran dan mengajarkannya." (HR. Bukhari)',
    '"Bacalah Al-Quran, sesungguhnya ia akan datang pada hari kiamat sebagai pemberi syafaat." (HR. Muslim)',
    '"Orang yang mahir membaca Al-Quran bersama para malaikat yang mulia dan taat." (HR. Bukhari)',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    final quote = _quotes[dayOfYear % _quotes.length];

    return HifzuCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: HifzuPalette.softPurple,
              borderRadius: BorderRadius.circular(HifzuRadii.sm),
            ),
            child: const Icon(
              Icons.format_quote_rounded,
              color: HifzuPalette.purple,
            ),
          ),
          const SizedBox(width: HifzuSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Motivasi Hari Ini',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: HifzuPalette.ink,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: HifzuSpacing.xs),
                Text(
                  quote,
                  style: const TextStyle(
                    color: HifzuPalette.muted,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Shared primitives
// ──────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: HifzuPalette.purple, size: 18),
        const SizedBox(width: HifzuSpacing.sm),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: HifzuPalette.ink,
          ),
        ),
      ],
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
