import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_provider.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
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
      body: childId == null
          ? const Center(child: HifzuLoadingIndicator())
          : _DashboardContent(
              childId: childId,
              studentName: child?.name,
              onSwitchStudent: () => showChildPickerSheet(context, ref),
            ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.childId,
    required this.studentName,
    required this.onSwitchStudent,
  });

  final String childId;
  final String? studentName;
  final VoidCallback onSwitchStudent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardProvider(childId)).asData?.value;
    final missionAsync = ref.watch(activeMissionProvider(childId));
    final bankEntries =
        ref.watch(bankEntriesProvider(childId)).asData?.value ?? const [];
    final installState = currentPwaInstallState(ref);

    return SafeArea(
      child: HifzuPage(
        maxWidth: 480,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            HifzuSpacing.lg,
            HifzuSpacing.sm,
            HifzuSpacing.lg,
            82,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DashboardHeader(
                studentName: studentName,
                onSwitchStudent: onSwitchStudent,
              ),
              const SizedBox(height: HifzuSpacing.md),
              if (installState.shouldShow) ...[
                _PwaInstallBanner(state: installState),
                const SizedBox(height: HifzuSpacing.md),
              ],
              _PrimaryMissionSection(
                missionAsync: missionAsync,
                bankEntries: bankEntries,
              ),
              const SizedBox(height: HifzuSpacing.md),
              _MurajaahDueCard(summary: summary),
              const SizedBox(height: HifzuSpacing.md),
              _StatsRow(summary: summary, bankEntries: bankEntries),
              const SizedBox(height: HifzuSpacing.md),
              const _QuranBrowserCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.studentName,
    required this.onSwitchStudent,
  });

  final String? studentName;
  final VoidCallback onSwitchStudent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const HifzuLogo.compact(height: 28),
        const SizedBox(width: HifzuSpacing.md),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: _ChildSwitcherButton(
              name: studentName,
              onTap: onSwitchStudent,
            ),
          ),
        ),
      ],
    );
  }
}

class _PwaInstallBanner extends ConsumerWidget {
  const _PwaInstallBanner({required this.state});

  final PwaInstallState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HifzuCard.soft(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: HifzuPalette.surface,
                  borderRadius: BorderRadius.circular(HifzuRadii.md),
                ),
                child: const Icon(
                  Icons.install_mobile_rounded,
                  color: HifzuPalette.deepPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: HifzuSpacing.sm),
              const Expanded(
                child: HifzuSectionHeader(
                  title: 'Pasang HIFZU di telefon anda',
                  subtitle:
                      'Akses hafazan anak dengan lebih mudah dari skrin utama.',
                ),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.sm),
          Row(
            children: [
              Expanded(
                child: HifzuButton.primary(
                  label: 'Pasang aplikasi',
                  onPressed: () => _handleInstall(context, ref),
                ),
              ),
              const SizedBox(width: HifzuSpacing.sm),
              SizedBox(
                width: 92,
                child: HifzuButton.ghost(
                  label: 'Nanti',
                  onPressed: () =>
                      ref.read(pwaInstallServiceProvider).dismiss(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleInstall(BuildContext context, WidgetRef ref) async {
    final service = ref.read(pwaInstallServiceProvider);
    final analytics = ref.read(pilotAnalyticsProvider);
    analytics.logEvent(PilotEvent.pwaInstallPrompted);

    if (state.mode == PwaInstallMode.iosInstructions) {
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => const _IosInstallInstructionsSheet(),
      );
      return;
    }

    final result = await service.install();
    if (result == PwaInstallResult.accepted) {
      analytics.logEvent(PilotEvent.pwaInstalled);
    }
  }
}

class _IosInstallInstructionsSheet extends StatelessWidget {
  const _IosInstallInstructionsSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(HifzuSpacing.md),
        child: HifzuBottomSheet(
          title: 'Untuk pasang HIFZU:',
          body: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _InstructionRow(number: '1', text: 'Tekan butang Share'),
              _InstructionRow(number: '2', text: 'Pilih "Add to Home Screen"'),
              _InstructionRow(number: '3', text: 'Tekan Add'),
            ],
          ),
          actions: [
            HifzuButton.primary(
              label: 'Faham',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstructionRow extends StatelessWidget {
  const _InstructionRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: HifzuPalette.softPurple,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: HifzuPalette.deepPurple,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: HifzuSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: HifzuPalette.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
      error: (_, _) => const _MissionErrorCard(),
      data: (mission) => mission == null
          ? const _NoMissionCard()
          : _ActiveMissionCard(
              mission: mission,
              progress: _progressFor(mission, bankEntries),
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

class _MissionErrorCard extends StatelessWidget {
  const _MissionErrorCard();

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      child: HifzuEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Misi tidak dapat dimuatkan',
        body: 'Sila cuba semula sebentar lagi.',
        ctaLabel: 'Cipta Misi Hafazan',
        onCtaPressed: () => context.go(AppRoutes.createMission),
      ),
    );
  }
}

class _ActiveMissionCard extends StatelessWidget {
  const _ActiveMissionCard({required this.mission, required this.progress});

  final Mission mission;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final target = mission.surahs.isEmpty ? null : mission.surahs.first;

    return HifzuCard.elevated(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: HifzuBadge(label: 'MISI AKTIF', tone: HifzuBadgeTone.info),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          Text(
            target?.name ?? mission.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: HifzuPalette.ink,
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: HifzuSpacing.xs),
          Text(
            target == null
                ? 'Misi hafazan aktif'
                : 'Ayah ${target.startAyah}-${target.endAyah}',
            style: const TextStyle(color: HifzuPalette.muted, fontSize: 13),
          ),
          const SizedBox(height: HifzuSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(HifzuRadii.pill),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 7,
              backgroundColor: HifzuPalette.softPurple,
              valueColor: const AlwaysStoppedAnimation(HifzuPalette.purple),
            ),
          ),
          const SizedBox(height: HifzuSpacing.xs),
          Text(
            '${(progress * 100).round()}% selesai',
            style: const TextStyle(color: HifzuPalette.muted, fontSize: 12),
          ),
          const SizedBox(height: HifzuSpacing.md),
          HifzuButton.primary(
            label: 'Sambung Hafazan',
            onPressed: () => context.go(AppRoutes.missions),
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
    return HifzuCard.elevated(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HifzuSectionHeader(
            title: 'Buat Misi Pertama',
            subtitle:
                'Misi hafazan membantu anda mengingat ayat Al-Quran dengan latihan harian yang tersusun.',
          ),
          const SizedBox(height: HifzuSpacing.lg),
          HifzuButton.primary(
            label: 'Buat Misi Pertama',
            onPressed: () => context.go(AppRoutes.createMission),
          ),
        ],
      ),
    );
  }
}

class _MurajaahDueCard extends StatelessWidget {
  const _MurajaahDueCard({required this.summary});

  final DashboardSummary? summary;

  @override
  Widget build(BuildContext context) {
    final dueCount = summary?.dueMurajaah ?? 0;
    final hasDue = dueCount > 0;

    return HifzuCard(
      variant: hasDue ? HifzuCardVariant.soft : HifzuCardVariant.standard,
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm + 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: hasDue
                  ? HifzuPalette.warningSoft
                  : HifzuPalette.softPurple,
              borderRadius: BorderRadius.circular(HifzuRadii.md),
            ),
            child: Icon(
              Icons.refresh_rounded,
              color: hasDue ? HifzuPalette.warning : HifzuPalette.deepPurple,
            ),
          ),
          const SizedBox(width: HifzuSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasDue
                      ? '$dueCount ayat perlu dimurajaah hari ini'
                      : 'Tiada murajaah hari ini',
                  style: const TextStyle(
                    color: HifzuPalette.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
                if (hasDue) ...[
                  const SizedBox(height: 2),
                  const Text(
                    'Anggaran masa: 5 minit',
                    style: TextStyle(
                      color: HifzuPalette.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasDue) ...[
            const SizedBox(width: HifzuSpacing.sm),
            SizedBox(
              width: 136,
              child: HifzuButton.outline(
                label: 'Mula Murajaah',
                onPressed: () => context.go(AppRoutes.murajaahSession),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.summary, required this.bankEntries});

  final DashboardSummary? summary;
  final List<BankEntry> bankEntries;

  @override
  Widget build(BuildContext context) {
    final memorizedSurahCount = bankEntries
        .where(
          (entry) => entry.status == 'memorized' || entry.status == 'mastered',
        )
        .map((entry) => entry.surahId)
        .toSet()
        .length;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Ayat dihafal',
            value: '${summary?.memorizedAyahs ?? 0}',
          ),
        ),
        const SizedBox(width: HifzuSpacing.md),
        Expanded(
          child: _StatTile(
            label: 'Surah dihafal',
            value: '$memorizedSurahCount',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      child: SizedBox(
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HifzuPalette.ink,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HifzuPalette.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuranBrowserCard extends ConsumerWidget {
  const _QuranBrowserCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open() {
      ref.read(pilotAnalyticsProvider).logEvent(PilotEvent.quranBrowserOpened);
      context.push(AppRoutes.quran);
    }

    return HifzuCard.soft(
      onTap: open,
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.md,
        vertical: HifzuSpacing.sm,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Al-Quran',
                  style: TextStyle(
                    color: HifzuPalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Baca semua surah',
                  style: TextStyle(color: HifzuPalette.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: HifzuSpacing.sm),
          SizedBox(
            width: 84,
            child: HifzuButton.ghost(label: 'Buka', onPressed: open),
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
    return const HifzuCard(
      child: Center(
        child: HifzuLoadingIndicator(semanticLabel: 'Memuatkan misi aktif'),
      ),
    );
  }
}

class _ChildSwitcherButton extends StatelessWidget {
  const _ChildSwitcherButton({required this.name, required this.onTap});

  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 176),
      child: Material(
        color: HifzuPalette.softPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: HifzuPalette.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(
              horizontal: HifzuSpacing.xs + 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HifzuStudentAvatar(name: name ?? 'Pelajar', size: 24),
                const SizedBox(width: HifzuSpacing.xs + 2),
                Flexible(
                  child: Text(
                    name ?? 'Pelajar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: HifzuPalette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: HifzuPalette.muted,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
