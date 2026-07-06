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
              onOpenProfile: () => context.push(AppRoutes.profile),
            ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.childId,
    required this.studentName,
    required this.onSwitchStudent,
    required this.onOpenProfile,
  });

  final String childId;
  final String? studentName;
  final VoidCallback onSwitchStudent;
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
            HifzuSpacing.md,
            HifzuSpacing.lg,
            bottomInset + HifzuSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DashboardHeader(
                studentName: studentName,
                onSwitchStudent: onSwitchStudent,
                onOpenProfile: onOpenProfile,
              ),
              const SizedBox(height: HifzuSpacing.lg),
              if (installState.shouldShow) ...[
                _PwaInstallBanner(state: installState),
                const SizedBox(height: HifzuSpacing.xl),
              ],
              const HifzuSectionHeader(
                title: 'Teruskan perjalanan tahfiz',
                subtitle: 'Pilih satu enjin untuk sesi hari ini.',
              ),
              const SizedBox(height: HifzuSpacing.lg),
              const _EngineGrid(),
              const SizedBox(height: HifzuSpacing.xxl),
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
    required this.onSwitchStudent,
    required this.onOpenProfile,
  });

  final String? studentName;
  final VoidCallback onSwitchStudent;
  final VoidCallback onOpenProfile;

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
        const SizedBox(width: HifzuSpacing.sm),
        _ProfileHeaderButton(name: studentName, onTap: onOpenProfile),
      ],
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
        const SizedBox(height: HifzuSpacing.md),
        _EngineCard(
          title: 'Hafazan',
          subtitle: 'Hafaz sabak baharu',
          icon: Icons.auto_stories_rounded,
          onTap: () => context.go(AppRoutes.missions),
        ),
        const SizedBox(height: HifzuSpacing.md),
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
    final titleColor = highlighted ? HifzuPalette.surface : HifzuPalette.ink;
    final subtitleColor = highlighted
        ? HifzuPalette.surfaceAlt
        : HifzuPalette.muted;
    final iconColor = highlighted
        ? HifzuPalette.deepPurple
        : HifzuPalette.surface;
    final iconBackground = highlighted
        ? HifzuPalette.surface
        : HifzuPalette.purple;
    final radius = BorderRadius.circular(HifzuRadii.xl);

    return FocusableActionDetector(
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
            child: AnimatedContainer(
              key: ValueKey('dashboard-engine-card-${widget.title}'),
              duration: HifzuMotion.micro,
              curve: HifzuMotion.enter,
              padding: const EdgeInsets.all(HifzuSpacing.lg),
              decoration: BoxDecoration(
                color: highlighted ? HifzuPalette.purple : HifzuPalette.surface,
                gradient: highlighted
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
                      )
                    : null,
                borderRadius: radius,
                border: Border.all(
                  color: highlighted
                      ? HifzuPalette.purple
                      : HifzuPalette.border,
                  width: _focused ? 1.6 : 1,
                ),
                boxShadow: highlighted
                    ? HifzuPalette.shadowHero
                    : HifzuPalette.shadowCard,
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(HifzuRadii.lg),
                    ),
                    child: Icon(widget.icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: HifzuSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: HifzuTypography.titleLarge.copyWith(
                            color: titleColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: HifzuSpacing.xs),
                        Text(
                          widget.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: HifzuTypography.bodySmall.copyWith(
                            color: subtitleColor,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: HifzuSpacing.sm),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: subtitleColor,
                    size: 24,
                  ),
                ],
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
        const HifzuSectionHeader(title: 'Ringkasan'),
        const SizedBox(height: HifzuSpacing.md),
        _InfoRow(
          label: 'Sasaran hari ini',
          value: targetText,
          icon: Icons.flag_rounded,
        ),
        const SizedBox(height: HifzuSpacing.md),
        _InfoRow(
          label: 'Streak semasa',
          value: '${summary?.currentStreak ?? 0} hari',
          icon: Icons.calendar_today_rounded,
        ),
        const SizedBox(height: HifzuSpacing.md),
        _InfoRow(
          label: 'Kemajuan terkini',
          value: '${summary?.memorizedAyahs ?? 0} ayat · $surahCount surah',
          icon: Icons.trending_up_rounded,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.symmetric(
        horizontal: HifzuSpacing.lg,
        vertical: HifzuSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: HifzuPalette.softPurple,
              borderRadius: BorderRadius.circular(HifzuRadii.md),
            ),
            child: Icon(icon, color: HifzuPalette.deepPurple, size: 18),
          ),
          const SizedBox(width: HifzuSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: HifzuTypography.labelMedium.copyWith(
                    color: HifzuPalette.muted,
                  ),
                ),
                const SizedBox(height: HifzuSpacing.xs),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HifzuTypography.titleSmall.copyWith(
                    color: HifzuPalette.ink,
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

class _ProfileHeaderButton extends StatelessWidget {
  const _ProfileHeaderButton({required this.name, required this.onTap});

  final String? name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Profil',
      child: Semantics(
        button: true,
        label: 'Buka profil',
        child: Material(
          color: HifzuPalette.softPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: HifzuPalette.border),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: HifzuStudentAvatar(name: name ?? 'Profil', size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
