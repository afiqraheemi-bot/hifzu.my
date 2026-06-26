import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                HifzuSpacing.xxl,
                HifzuSpacing.lg,
                HifzuSpacing.xxl,
                HifzuSpacing.xxxl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: HifzuLogo.compact(height: 26),
                    ),
                    const SizedBox(height: HifzuSpacing.xxl),
                    const AuthIllustration(height: 200),
                    const SizedBox(height: HifzuSpacing.xxl),
                    Text(
                      'Temani anak menghafaz,\nsatu ayat pada satu masa.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: HifzuPalette.ink,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                            letterSpacing: -0.8,
                          ),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    const Text(
                      'Rutin hafazan yang ringkas, menyeronokkan dan mudah dipantau oleh ibu bapa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: HifzuPalette.muted,
                        fontSize: 15,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.xxl),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: HifzuSpacing.sm,
                      runSpacing: HifzuSpacing.sm,
                      children: [
                        TrustPill(
                          icon: Icons.timer_outlined,
                          label: '5–10 minit sehari',
                        ),
                        TrustPill(
                          icon: Icons.family_restroom_rounded,
                          label: 'Dibina untuk keluarga',
                        ),
                        TrustPill(
                          icon: Icons.lock_outline_rounded,
                          label: 'Selamat & peribadi',
                        ),
                      ],
                    ),
                    const SizedBox(height: HifzuSpacing.xxxl),
                    FilledButton(
                      onPressed: () => context.go(AppRoutes.register),
                      child: const Text('Mulakan Perjalanan Anak'),
                    ),
                    const SizedBox(height: HifzuSpacing.md),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: const Text('Saya sudah mempunyai akaun'),
                    ),
                    const SizedBox(height: HifzuSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: HifzuPalette.muted,
                        ),
                        SizedBox(width: HifzuSpacing.xs),
                        Text(
                          'Data keluarga anda dilindungi sepenuhnya',
                          style: TextStyle(
                            color: HifzuPalette.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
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
