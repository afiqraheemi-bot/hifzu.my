import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _logout(WidgetRef ref) async {
    ref.read(pilotAnalyticsProvider).logEvent(PilotEvent.logout);
    await ref.read(authControllerProvider.notifier).logout();
    ref.invalidate(selectedChildProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value.user;
    final child = ref.watch(selectedChildDataProvider);
    final childId = ref.watch(selectedChildProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: const [HifzuHomeButton()],
      ),
      body: HifzuPage(
        child: ListView(
          padding: HifzuPageInsets.list,
          children: [
            // ── Child profile hero ────────────────────────────────────────────
            HifzuCard(
              padding: const EdgeInsets.all(HifzuSpacing.xxl),
              child: Column(
                children: [
                  HifzuStudentAvatar(
                    name: child?.name ?? 'Pelajar',
                    imageUrl: child?.avatarUrl,
                    selected: child != null,
                    size: 80,
                  ),
                  const SizedBox(height: HifzuSpacing.lg),
                  HifzuSectionHeader(
                    title: child?.name ?? 'Tiada profil dipilih',
                    subtitle: child == null
                        ? 'Pilih profil pelajar untuk meneruskan hafazan.'
                        : 'Hafaz Lebih Baik.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.md),
            HifzuButton.outline(
              label: 'Tukar pelajar',
              icon: const Icon(Icons.switch_account_outlined),
              semanticLabel: 'Tukar profil pelajar',
              onPressed: () => showChildPickerSheet(context, ref),
            ),
            const SizedBox(height: HifzuSpacing.lg),

            // ── Hafazan stats ─────────────────────────────────────────────────
            if (childId != null) ...[
              const HifzuSectionHeader(title: 'Profil Tahfiz'),
              const SizedBox(height: HifzuSpacing.sm),
              _HafazanStatsSection(childId: childId),
              const SizedBox(height: HifzuSpacing.lg),
            ],

            // ── Auth user info ────────────────────────────────────────────────
            if (user != null) ...[
              const HifzuSectionHeader(title: 'Akaun'),
              const SizedBox(height: HifzuSpacing.sm),
              HifzuCard(
                child: Row(
                  children: [
                    HifzuStudentAvatar(name: user.name, size: 42),
                    const SizedBox(width: HifzuSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: HifzuPalette.ink,
                            ),
                          ),
                          Text(
                            user.email,
                            style: const TextStyle(
                              color: HifzuPalette.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HifzuSpacing.lg),
            ],

            // ── Settings ──────────────────────────────────────────────────────
            const HifzuSectionHeader(title: 'Tetapan'),
            const SizedBox(height: HifzuSpacing.sm),
            HifzuButton.danger(
              label: 'Log Keluar',
              icon: const Icon(Icons.logout_rounded),
              semanticLabel: 'Log keluar daripada akaun',
              onPressed: () => _logout(ref),
            ),
            const SizedBox(height: HifzuSpacing.xxxl),

            // ── Branding ─────────────────────────────────────────────────────
            const Center(
              child: Column(
                children: [
                  HifzuLogo.compact(height: 22),
                  SizedBox(height: HifzuSpacing.xs),
                  Text(
                    'Hafaz Lebih Baik.',
                    style: TextStyle(
                      color: HifzuPalette.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hafazan stats section ──────────────────────────────────────────────────────

class _HafazanStatsSection extends ConsumerWidget {
  const _HafazanStatsSection({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(bankEntriesProvider(childId));
    final missionAsync = ref.watch(activeMissionProvider(childId));

    final entries = entriesAsync.asData?.value ?? [];
    final totalAyahs = entries.length;
    final totalSurahs = entries.map((e) => e.surahId).toSet().length;
    final mission = missionAsync.asData?.value;
    final missionTarget = mission?.surahs.isNotEmpty == true
        ? mission!.surahs.first
        : null;
    final missionLabel = missionTarget == null
        ? 'Tiada sasaran aktif'
        : '${missionTarget.name} · Ayah ${missionTarget.startAyah}-${missionTarget.endAyah}';
    final scheduledEntries =
        entries.where((entry) => entry.nextRevisionAt != null).toList()
          ..sort((a, b) => a.nextRevisionAt!.compareTo(b.nextRevisionAt!));
    final nextRevision = scheduledEntries.isEmpty
        ? 'Belum dijadualkan'
        : _formatRevisionDate(scheduledEntries.first.nextRevisionAt!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileInfoCard(
          rows: [
            _ProfileInfoRow(
              icon: Icons.flag_rounded,
              label: 'Sasaran semasa',
              value: missionLabel,
            ),
            _ProfileInfoRow(
              icon: Icons.auto_stories_rounded,
              label: 'Surah dihafal',
              value: '$totalSurahs surah · $totalAyahs ayat',
            ),
            _ProfileInfoRow(
              icon: Icons.replay_rounded,
              label: 'Jadual murajaah',
              value: nextRevision,
            ),
            _ProfileInfoRow(
              icon: Icons.menu_book_rounded,
              label: 'Statistik bacaan',
              value: '$totalAyahs ayat direkodkan',
            ),
            const _ProfileInfoRow(
              icon: Icons.history_rounded,
              label: 'Sejarah sesi',
              value: 'Dipaparkan selepas sesi selesai',
            ),
          ],
        ),
        const SizedBox(height: HifzuSpacing.sm),
        HifzuButton.outline(
          label: 'Jadual Murajaah',
          icon: const Icon(Icons.replay_rounded),
          onPressed: () => context.go(AppRoutes.murajaah),
        ),
      ],
    );
  }
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({required this.rows});

  final List<_ProfileInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            rows[index],
            if (index != rows.length - 1)
              const Divider(
                color: HifzuPalette.border,
                height: HifzuSpacing.lg,
              ),
          ],
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: HifzuPalette.deepPurple, size: 18),
        const SizedBox(width: HifzuSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: HifzuPalette.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _formatRevisionDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final revisionDay = DateTime(date.year, date.month, date.day);
  final days = revisionDay.difference(today).inDays;
  if (days <= 0) return 'Hari ini';
  if (days == 1) return 'Esok';
  return '$days hari lagi';
}
