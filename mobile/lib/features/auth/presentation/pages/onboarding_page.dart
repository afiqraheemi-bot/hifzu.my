import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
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
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: HifzuLogo.compact(),
                    ),
                    const SizedBox(height: 20),
                    const AuthIllustration(height: 160),
                    Text(
                      'Temani anak menghafaz,\nsatu ayat pada satu masa.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: HifzuPalette.ink,
                            fontWeight: FontWeight.w900,
                            height: 1.18,
                            letterSpacing: -0.8,
                          ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Rutin hafazan yang ringkas, menyeronokkan dan mudah dipantau oleh ibu bapa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: HifzuPalette.muted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TrustPill(
                          icon: Icons.timer_outlined,
                          label: '5-10 minit sehari',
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
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: () => context.go(AppRoutes.register),
                      child: const Text('Mulakan Perjalanan Anak'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: const Text('Saya sudah mempunyai akaun'),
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
