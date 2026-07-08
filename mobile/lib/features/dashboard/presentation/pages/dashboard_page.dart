import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_provider.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';
import 'package:hifzu_mobile/core/theme/hifzu_motion.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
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
              onOpenProfile: () => context.push(AppRoutes.profile),
            ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.childId,
    required this.studentName,
    required this.onOpenProfile,
  });

  final String childId;
  final String? studentName;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardProvider(childId)).asData?.value;
    final mission = ref.watch(activeMissionProvider(childId)).asData?.value;
    final bankEntries =
        ref.watch(bankEntriesProvider(childId)).asData?.value ?? const [];
    final installState = currentPwaInstallState(ref);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SafeArea(
      child: HifzuPage(
        maxWidth: 480,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            HifzuSpacing.lg,
            HifzuSpacing.sm,
            HifzuSpacing.lg,
            bottomInset + HifzuSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DashboardHeader(
                studentName: studentName,
                onOpenProfile: onOpenProfile,
              ),
              const SizedBox(height: HifzuSpacing.xxl),
              if (installState.shouldShow) ...[
                _PwaInstallBanner(state: installState),
                const SizedBox(height: HifzuSpacing.xxl),
              ],
              _DashboardGreeting(studentName: studentName),
              const SizedBox(height: HifzuSpacing.xxl),
              const _DashboardSectionLabel(
                title: 'Mod pembelajaran',
                subtitle: 'Pilih cara belajar yang sesuai untuk hari ini.',
              ),
              const SizedBox(height: HifzuSpacing.md),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: HifzuSpacing.sm),
                child: _EngineGrid(),
              ),
              const SizedBox(height: HifzuSpacing.xxxl),
              _SecondaryInfoSection(
                summary: summary,
                mission: mission,
                bankEntries: bankEntries,
              ),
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
    required this.onOpenProfile,
  });

  final String? studentName;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const HifzuLogo.compact(height: 25),
        const SizedBox(width: HifzuSpacing.md),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: _ProfileHeaderChip(name: studentName, onTap: onOpenProfile),
          ),
        ),
      ],
    );
  }
}

class _DashboardGreeting extends StatelessWidget {
  const _DashboardGreeting({required this.studentName});

  final String? studentName;

  @override
  Widget build(BuildContext context) {
    final name = _firstName(studentName ?? 'Pelajar');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assalamualaikum, $name',
          style: HifzuTypography.titleLarge.copyWith(
            fontSize: 18,
            color: HifzuPalette.ink,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            height: 1.2,
          ),
        ),
        const SizedBox(height: HifzuSpacing.sm),
        Text(
          'Bersedia sambung hafazan hari ini?',
          style: HifzuTypography.bodyMedium.copyWith(
            color: HifzuPalette.muted,
            fontWeight: FontWeight.w400,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  String _firstName(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isEmpty ? 'Pelajar' : parts.first;
  }
}

class _ResumeSummaryRow extends ConsumerWidget {
  const _ResumeSummaryRow({required this.mission});

  final Mission? mission;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = mission?.surahs.isNotEmpty == true
        ? mission!.surahs.first
        : null;
    final hasMission = mission != null && target != null;
    final title = hasMission ? target.name : 'Mulakan misi hafazan';
    final subtitle = hasMission
        ? 'Ayat ${target.startAyah}-${target.endAyah}'
        : 'Pilih sasaran untuk hari ini';
    final cta = hasMission ? 'Sambung →' : 'Cipta misi →';

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: HifzuPalette.surface,
        borderRadius: BorderRadius.all(Radius.circular(HifzuRadii.lg)),
        boxShadow: [
          BoxShadow(
            color: Color(0x07241F4B),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: const BorderRadius.all(Radius.circular(HifzuRadii.lg)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(HifzuRadii.lg)),
          onTap: () {
            if (hasMission) {
              ref.read(selectedMissionProvider.notifier).select(mission!);
              context.push(AppRoutes.hafazan);
            } else {
              context.push(AppRoutes.createMission);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HifzuSpacing.lg,
              vertical: HifzuSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: HifzuPalette.softPurple,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: HifzuPalette.deepPurple,
                    size: 15,
                  ),
                ),
                const SizedBox(width: HifzuSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sambung sesi terakhir',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HifzuTypography.labelMedium.copyWith(
                          color: HifzuPalette.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: HifzuSpacing.xs),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HifzuTypography.bodyMedium.copyWith(
                          color: HifzuPalette.ink,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HifzuTypography.labelMedium.copyWith(
                          color: HifzuPalette.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: HifzuSpacing.sm),
                Text(
                  cta,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  textAlign: TextAlign.end,
                  style: HifzuTypography.bodySmall.copyWith(
                    color: HifzuPalette.muted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EngineGrid extends StatelessWidget {
  const _EngineGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _EngineCard(
          title: 'Mutalaah',
          subtitle: 'Baca sambil melihat Mushaf',
          icon: Icons.menu_book_rounded,
          onTap: () => context.push(AppRoutes.mutalaah),
        ),
        const SizedBox(height: HifzuSpacing.sm),
        _EngineCard(
          title: 'Hafazan',
          subtitle: 'Hafal sabak baharu',
          icon: Icons.auto_stories_rounded,
          onTap: () => context.go(AppRoutes.missions),
        ),
        const SizedBox(height: HifzuSpacing.sm),
        _EngineCard(
          title: 'Murajaah',
          subtitle: 'Ulang hafalan terdahulu',
          icon: Icons.replay_rounded,
          onTap: () => context.go(AppRoutes.murajaah),
        ),
      ],
    );
  }
}

class _EngineCard extends StatefulWidget {
  const _EngineCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_EngineCard> createState() => _EngineCardState();
}

class _EngineCardState extends State<_EngineCard> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _highlighted => _hovered || _focused || _pressed;

  Future<void> _handleTap() async {
    if (!_pressed) {
      setState(() => _pressed = true);
    }
    await Future<void>.delayed(HifzuMotion.instant);
    if (!mounted) return;
    setState(() => _pressed = false);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = _highlighted;
    final titleColor = highlighted ? HifzuPalette.deepPurple : HifzuPalette.ink;
    final subtitleColor =
        highlighted ? HifzuPalette.deepPurple : HifzuPalette.muted;
    final iconColor =
        highlighted ? HifzuPalette.deepPurple : HifzuPalette.muted;
    // softPurple (brand-tinted) at rest; lavender (deeper tint) when active
    final iconBackground =
        highlighted ? HifzuPalette.lavender : HifzuPalette.softPurple;
    final radius = BorderRadius.circular(HifzuRadii.lg);

    // Decoration lives outside Material so boxShadow is not clipped by the
    // Material clip that contains the InkWell ripple.
    return AnimatedContainer(
      key: ValueKey('dashboard-engine-card-${widget.title}'),
      duration: HifzuMotion.micro,
      curve: HifzuMotion.enter,
      decoration: BoxDecoration(
        color: highlighted ? HifzuPalette.softPurple : HifzuPalette.surface,
        borderRadius: radius,
        // No resting border — shadow separates card from cream background.
        // Lavender border appears only when active/focused.
        border: highlighted
            ? Border.all(
                color: HifzuPalette.lavender,
                width: _focused ? 1.5 : 1,
              )
            : null,
        boxShadow: highlighted
            ? null
            : const [
                BoxShadow(
                  color: Color(0x07241F4B),
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: FocusableActionDetector(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap();
              return null;
            },
          ),
        },
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: Semantics(
          button: true,
          label: widget.title,
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              onTap: _handleTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapCancel: () => setState(() => _pressed = false),
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: HifzuSpacing.lg,
                  vertical: HifzuSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(widget.icon, color: iconColor, size: 13),
                    ),
                    const SizedBox(width: HifzuSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: HifzuTypography.titleMedium.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                          const SizedBox(height: HifzuSpacing.xs),
                          Text(
                            widget.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HifzuTypography.bodyMedium.copyWith(
                              color: subtitleColor,
                              fontWeight: FontWeight.w400,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryInfoSection extends StatelessWidget {
  const _SecondaryInfoSection({
    required this.summary,
    required this.mission,
    required this.bankEntries,
  });

  final DashboardSummary? summary;
  final Mission? mission;
  final List<BankEntry> bankEntries;

  @override
  Widget build(BuildContext context) {
    final target = mission?.surahs.isNotEmpty == true
        ? mission!.surahs.first
        : null;
    final targetText = target == null
        ? 'Belum ada sasaran aktif'
        : '${target.name} · Ayah ${target.startAyah}-${target.endAyah}';
    final surahCount = bankEntries
        .where(
          (entry) => entry.status == 'memorized' || entry.status == 'mastered',
        )
        .map((entry) => entry.surahId)
        .toSet()
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _DashboardSectionLabel(title: 'Ringkasan', secondary: true),
        const SizedBox(height: HifzuSpacing.md),
        _ResumeSummaryRow(mission: mission),
        const SizedBox(height: HifzuSpacing.xs),
        _SummaryMetrics(
          metrics: [
            _InfoMetric(label: 'Sasaran', value: targetText, primary: true),
            _InfoMetric(
              label: 'Streak',
              value: '${summary?.currentStreak ?? 0} hari',
            ),
            _InfoMetric(
              label: 'Kemajuan',
              value: '${summary?.memorizedAyahs ?? 0} ayat · $surahCount surah',
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoMetric {
  const _InfoMetric({
    required this.label,
    required this.value,
    this.primary = false,
  });

  final String label;
  final String value;
  // Primary metrics receive more visual weight (larger padding, bolder value).
  final bool primary;
}

class _SummaryMetrics extends StatelessWidget {
  const _SummaryMetrics({required this.metrics});

  final List<_InfoMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRow = constraints.maxWidth >= 430;

        if (useRow) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < metrics.length; index++) ...[
                // Primary metric gets double the flex so it visually leads.
                Expanded(
                  flex: metrics[index].primary ? 2 : 1,
                  child: _InfoMetricTile(metric: metrics[index]),
                ),
                if (index != metrics.length - 1)
                  const SizedBox(width: HifzuSpacing.sm),
              ],
            ],
          );
        }

        return Column(
          children: [
            for (var index = 0; index < metrics.length; index++) ...[
              _InfoMetricTile(metric: metrics[index]),
              if (index != metrics.length - 1)
                const SizedBox(height: HifzuSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

class _InfoMetricTile extends StatelessWidget {
  const _InfoMetricTile({required this.metric});

  final _InfoMetric metric;

  @override
  Widget build(BuildContext context) {
    final primary = metric.primary;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: HifzuPalette.surface,
        borderRadius: BorderRadius.all(Radius.circular(HifzuRadii.lg)),
        boxShadow: [
          BoxShadow(
            color: Color(0x05241F4B),
            blurRadius: 8,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: primary ? HifzuSpacing.lg : HifzuSpacing.md,
          vertical: primary ? HifzuSpacing.md : HifzuSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              metric.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HifzuTypography.labelMedium.copyWith(
                color: HifzuPalette.muted,
                fontWeight: FontWeight.w400,
                height: 1.3,
              ),
            ),
            const SizedBox(height: HifzuSpacing.xs),
            Text(
              metric.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: HifzuTypography.bodyMedium.copyWith(
                color: HifzuPalette.ink,
                fontWeight: primary ? FontWeight.w600 : FontWeight.w400,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSectionLabel extends StatelessWidget {
  const _DashboardSectionLabel({
    required this.title,
    this.subtitle,
    this.secondary = false,
  });

  final String title;
  final String? subtitle;
  // Secondary labels (e.g. "Ringkasan") recede behind primary section titles.
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: HifzuTypography.titleMedium.copyWith(
            color: secondary ? HifzuPalette.muted : HifzuPalette.ink,
            fontWeight: secondary ? FontWeight.w500 : FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: HifzuTypography.bodySmall.copyWith(
              color: HifzuPalette.muted,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ],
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

class _ProfileHeaderChip extends StatelessWidget {
  const _ProfileHeaderChip({required this.name, required this.onTap});

  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = _shortName(name ?? 'Profil');

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 168),
      child: Tooltip(
        message: 'Profil',
        child: Semantics(
          button: true,
          label: 'Buka profil $label',
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Ink(
                height: 40,
                padding: const EdgeInsetsDirectional.only(
                  start: 4,
                  end: HifzuSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: HifzuPalette.softPurple,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: HifzuPalette.border),
                  boxShadow: HifzuPalette.shadowCard,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HifzuStudentAvatar(name: name ?? 'Profil', size: 32),
                    const SizedBox(width: HifzuSpacing.sm),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HifzuTypography.labelLarge.copyWith(
                          color: HifzuPalette.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: HifzuSpacing.xs),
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
        ),
      ),
    );
  }

  String _shortName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Profil';
    if (trimmed.characters.length <= 12) return trimmed;

    return '${trimmed.characters.take(12).toString().trimRight()}…';
  }
}
