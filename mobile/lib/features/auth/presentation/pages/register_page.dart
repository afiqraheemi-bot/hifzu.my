import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/features/auth/application/auth_controller.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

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
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Kembali',
                          onPressed: () => context.go(AppRoutes.onboarding),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const Spacer(),
                        const HifzuLogo.compact(),
                        const Spacer(),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: HifzuSpacing.xxl),
                    AuthCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Mulakan bersama Hifzu',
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
                              'Cipta akaun ibu bapa. Profil anak ditambah selepas ini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: HifzuPalette.muted,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: HifzuSpacing.xxl),
                            TextFormField(
                              controller: _name,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              decoration: const InputDecoration(
                                labelText: 'Nama ibu atau bapa',
                                prefixIcon:
                                    Icon(Icons.person_outline_rounded),
                              ),
                              validator: (v) =>
                                  v == null || v.trim().length < 2
                                      ? 'Masukkan nama anda.'
                                      : null,
                            ),
                            const SizedBox(height: HifzuSpacing.md),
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
                            const SizedBox(height: HifzuSpacing.md),
                            TextFormField(
                              controller: _password,
                              obscureText: !_showPassword,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Kata laluan',
                                helperText: 'Sekurang-kurangnya 8 aksara',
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
                                  v == null || v.length < 8
                                      ? 'Gunakan sekurang-kurangnya 8 aksara.'
                                      : null,
                            ),
                            const SizedBox(height: HifzuSpacing.md),
                            TextFormField(
                              controller: _confirmation,
                              obscureText: !_showPassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(auth.isLoading),
                              decoration: const InputDecoration(
                                labelText: 'Sahkan kata laluan',
                                prefixIcon:
                                    Icon(Icons.verified_user_outlined),
                              ),
                              validator: (v) => v != _password.text
                                  ? 'Kata laluan tidak sepadan.'
                                  : null,
                            ),
                            if (auth.hasError) ...[
                              const SizedBox(height: HifzuSpacing.lg),
                              AuthErrorBanner(message: auth.error.toString()),
                            ],
                            const SizedBox(height: HifzuSpacing.xl),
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
                                  : const Text('Cipta Akaun Percuma'),
                            ),
                            const SizedBox(height: HifzuSpacing.md),
                            const Text(
                              'Dengan mendaftar, anda bersetuju untuk menggunakan Hifzu bagi tujuan pembelajaran keluarga.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: HifzuPalette.muted,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: HifzuSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Sudah mempunyai akaun?',
                                  style: TextStyle(fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.go(AppRoutes.login),
                                  child: const Text('Log masuk'),
                                ),
                              ],
                            ),
                          ],
                        ),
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

  void _submit(bool loading) {
    if (loading || !_formKey.currentState!.validate()) return;
    ref
        .read(authControllerProvider.notifier)
        .register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
  }
}
