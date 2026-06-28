import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _logout(WidgetRef ref) async {
    ref.read(pilotAnalyticsProvider).logEvent(PilotEvent.logout);
    await ref.read(authControllerProvider.notifier).logout();
    ref.invalidate(selectedChildProvider);
  }

  static String _levelLabel(String? level) => switch (level) {
    'intermediate' => 'Sederhana',
    'advanced' => 'Mahir',
    'beginner' => 'Pemula',
    _ => 'Pemula',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value.user;
    final child = ref.watch(selectedChildDataProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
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
                  if (child != null) ...[
                    const SizedBox(height: HifzuSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: HifzuSpacing.sm,
                      runSpacing: HifzuSpacing.sm,
                      children: [
                        HifzuBadge(
                          label: _levelLabel(child.learningLevel),
                          tone: HifzuBadgeTone.info,
                          semanticLabel:
                              'Tahap pelajar ${_levelLabel(child.learningLevel)}',
                        ),
                        HifzuBadge(
                          label: '${child.totalXp} XP',
                          tone: HifzuBadgeTone.gold,
                        ),
                      ],
                    ),
                  ],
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

            // ── Logout ────────────────────────────────────────────────────────
            const HifzuSectionHeader(title: 'Sesi'),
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
