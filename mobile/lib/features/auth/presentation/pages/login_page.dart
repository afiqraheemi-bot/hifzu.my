import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/analytics/pilot_analytics.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<AuthState>>(authControllerProvider, (prev, next) {
      if (next.hasValue &&
          (next.value?.isAuthenticated ?? false) &&
          !(prev?.value?.isAuthenticated ?? false)) {
        ref.read(pilotAnalyticsProvider).logEvent(PilotEvent.login);
      }
    });

    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: HifzuSpacing.xxl,
                vertical: HifzuSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: HifzuLogo.full(height: 48)),
                    const SizedBox(height: HifzuSpacing.xxl),
                    AuthCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Selamat kembali',
                              textAlign: TextAlign.center,
                              style:
                                  Theme.of(context).textTheme.headlineSmall
                                      ?.copyWith(
                                        color: HifzuPalette.ink,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.3,
                                      ),
                            ),
                            const SizedBox(height: HifzuSpacing.sm),
                            const Text(
                              'Sambung perjalanan hafazan anak anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: HifzuPalette.muted,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: HifzuSpacing.xxl),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              decoration: const InputDecoration(
                                labelText: 'E-mel',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                              validator: (v) =>
                                  v == null || !v.contains('@')
                                      ? 'Masukkan alamat e-mel yang sah.'
                                      : null,
                            ),
                            const SizedBox(height: HifzuSpacing.lg),
                            TextFormField(
                              controller: _password,
                              obscureText: !_showPassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _submit(auth.isLoading),
                              decoration: InputDecoration(
                                labelText: 'Kata laluan',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _showPassword
                                      ? 'Sembunyikan kata laluan'
                                      : 'Lihat kata laluan',
                                  onPressed: () => setState(
                                    () => _showPassword = !_showPassword,
                                  ),
                                  icon: Icon(
                                    _showPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (v) =>
                                  v == null || v.isEmpty
                                      ? 'Kata laluan diperlukan.'
                                      : null,
                            ),
                            if (auth.hasError) ...[
                              const SizedBox(height: HifzuSpacing.lg),
                              AuthErrorBanner(message: auth.error.toString()),
                            ],
                            const SizedBox(height: HifzuSpacing.xxl),
                            FilledButton(
                              onPressed: auth.isLoading
                                  ? null
                                  : () => _submit(false),
                              child: auth.isLoading
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text('Log Masuk'),
                            ),
                            const SizedBox(height: HifzuSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Belum mempunyai akaun?',
                                  style: TextStyle(fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.go(AppRoutes.register),
                                  child: const Text('Daftar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.xl),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: HifzuPalette.muted,
                        ),
                        SizedBox(width: HifzuSpacing.xs),
                        Text(
                          'Data keluarga anda dilindungi',
                          style: TextStyle(
                            color: HifzuPalette.muted,
                            fontSize: 12,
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

  void _submit(bool loading) {
    if (loading || !_formKey.currentState!.validate()) return;
    ref
        .read(authControllerProvider.notifier)
        .login(email: _email.text.trim(), password: _password.text);
  }
}
