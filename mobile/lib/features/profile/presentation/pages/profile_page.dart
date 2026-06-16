import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    await ref.read(authControllerProvider.notifier).logout();
    // Reset in-memory child selection so the next login starts clean.
    ref.invalidate(selectedChildProvider);
    // Router redirect handles navigation to /welcome automatically.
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
            // ── Auth user card ──────────────────────────────────
            if (user != null) ...[
              HifzuCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: HifzuPalette.softPurple,
                      foregroundColor: HifzuPalette.purple,
                      child: Text(
                        user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(fontWeight: FontWeight.w800),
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
              const SizedBox(height: HifzuSpacing.md),
            ],

            // ── Selected child card ──────────────────────────────
            HifzuCard(
              padding: const EdgeInsets.all(HifzuSpacing.xxl),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: HifzuPalette.softPurple,
                    foregroundColor: HifzuPalette.purple,
                    child: child?.name.isNotEmpty == true
                        ? Text(
                            child!.name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : const Icon(Icons.person_rounded, size: 34),
                  ),
                  const SizedBox(height: HifzuSpacing.lg),
                  Text(
                    child?.name ?? 'Tiada profil dipilih',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: HifzuPalette.ink,
                    ),
                  ),
                  if (child != null) ...[
                    const SizedBox(height: HifzuSpacing.xs),
                    Text(
                      '${child.totalXp} XP · ${child.learningLevel}',
                      style: const TextStyle(color: HifzuPalette.muted),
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
            const SizedBox(height: HifzuSpacing.sm),

            // ── Logout ──────────────────────────────────────────
            OutlinedButton.icon(
              onPressed: () => _logout(ref),
              style: OutlinedButton.styleFrom(
                foregroundColor: HifzuPalette.danger,
                side: const BorderSide(color: HifzuPalette.danger),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Keluar'),
            ),
            const SizedBox(height: HifzuSpacing.md),

            // ── Branding footer ─────────────────────────────────
            HifzuCard(
              child: Row(
                children: [
                  const HifzuLogo.compact(height: 24),
                  const SizedBox(width: HifzuSpacing.lg),
                  Expanded(
                    child: Text(
                      'Hafazan yang tersusun, murajaah yang konsisten.',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: HifzuPalette.muted,
                      ),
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
