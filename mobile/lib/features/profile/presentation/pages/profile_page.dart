import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/child_picker_sheet.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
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
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: child?.name.isNotEmpty == true
                        ? Center(
                            child: Text(
                              child!.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.person_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                  ),
                  const SizedBox(height: HifzuSpacing.lg),
                  Text(
                    child?.name ?? 'Tiada profil dipilih',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: HifzuPalette.ink,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (child != null) ...[
                    const SizedBox(height: HifzuSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HifzuSpacing.md,
                        vertical: HifzuSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: HifzuPalette.softPurple,
                        borderRadius: BorderRadius.circular(HifzuRadii.pill),
                      ),
                      child: Text(
                        '${child.totalXp} XP · ${child.learningLevel}',
                        style: const TextStyle(
                          color: HifzuPalette.deepPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: HifzuSpacing.md),
            OutlinedButton.icon(
              onPressed: () => showChildPickerSheet(context, ref),
              icon: const Icon(Icons.switch_account_outlined),
              label: const Text('Tukar pelajar'),
            ),
            const SizedBox(height: HifzuSpacing.lg),

            // ── Auth user info ────────────────────────────────────────────────
            if (user != null) ...[
              const _SectionLabel(label: 'Akaun'),
              const SizedBox(height: HifzuSpacing.sm),
              HifzuCard(
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: HifzuPalette.softPurple,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: HifzuPalette.purple,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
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
            const _SectionLabel(label: 'Sesi'),
            const SizedBox(height: HifzuSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _logout(ref),
              style: OutlinedButton.styleFrom(
                foregroundColor: HifzuPalette.danger,
                side: const BorderSide(color: HifzuPalette.danger),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Keluar'),
            ),
            const SizedBox(height: HifzuSpacing.xxxl),

            // ── Branding ─────────────────────────────────────────────────────
            const Center(
              child: Column(
                children: [
                  HifzuLogo.compact(height: 22),
                  SizedBox(height: HifzuSpacing.xs),
                  Text(
                    'Memorize Better.',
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: HifzuPalette.muted,
        letterSpacing: 1.0,
      ),
    );
  }
}
