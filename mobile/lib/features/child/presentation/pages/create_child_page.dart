import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';

class CreateChildPage extends ConsumerStatefulWidget {
  const CreateChildPage({super.key});

  @override
  ConsumerState<CreateChildPage> createState() => _CreateChildPageState();
}

class _CreateChildPageState extends ConsumerState<CreateChildPage> {
  static const _avatars = ['🌙', '⭐', '🚀', '🌈', '🦋'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  int? _age;
  String? _gender;
  String? _avatar;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createChildControllerProvider);
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _ProgressHeader(),
                    const SizedBox(height: 22),
                    const Align(
                      alignment: Alignment.center,
                      child: HifzuLogo.compact(),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Siapa yang akan memulakan\nperjalanan hafazan?',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: HifzuPalette.ink,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Cipta profil anak untuk mula menghafal Al-Quran.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: HifzuPalette.muted, fontSize: 15),
                    ),
                    const SizedBox(height: 22),
                    AuthCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nama anak',
                                hintText: 'Contoh: Aisyah',
                                prefixIcon: Icon(
                                  Icons.sentiment_satisfied_alt_rounded,
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.trim().length < 2
                                  ? 'Masukkan nama anak.'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _age,
                                    decoration: const InputDecoration(
                                      labelText: 'Umur',
                                      prefixIcon: Icon(Icons.cake_outlined),
                                    ),
                                    items: [
                                      for (var age = 5; age <= 15; age++)
                                        DropdownMenuItem(
                                          value: age,
                                          child: Text('$age tahun'),
                                        ),
                                    ],
                                    onChanged: (value) =>
                                        setState(() => _age = value),
                                    validator: (value) =>
                                        value == null ? 'Pilih umur.' : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _gender,
                                    decoration: const InputDecoration(
                                      labelText: 'Jantina',
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'male',
                                        child: Text('Lelaki'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'female',
                                        child: Text('Perempuan'),
                                      ),
                                    ],
                                    onChanged: (value) =>
                                        setState(() => _gender = value),
                                    validator: (value) =>
                                        value == null ? 'Pilih jantina.' : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Pilih avatar (pilihan)',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                for (final avatar in _avatars)
                                  _AvatarOption(
                                    avatar: avatar,
                                    selected: _avatar == avatar,
                                    onTap: () => setState(
                                      () => _avatar = _avatar == avatar
                                          ? null
                                          : avatar,
                                    ),
                                  ),
                              ],
                            ),
                            if (state.hasError) ...[
                              const SizedBox(height: 16),
                              AuthErrorBanner(message: state.error.toString()),
                            ],
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: state.isLoading ? null : _submit,
                              child: state.isLoading
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text('Teruskan'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Maklumat ini membantu Hifzu menyesuaikan perjalanan pembelajaran anak.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: HifzuPalette.muted, fontSize: 11),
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final child = await ref
        .read(createChildControllerProvider.notifier)
        .create(
          name: _name.text.trim(),
          learningLevel: 'beginner',
          age: _age!,
          gender: _gender!,
          avatarUrl: _avatar == null
              ? null
              : 'https://api.dicebear.com/9.x/fun-emoji/svg?seed=${Uri.encodeComponent(_avatar!)}',
        );
    if (child != null && mounted) context.go(AppRoutes.dashboard);
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: () => context.go(AppRoutes.children),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(999)),
            child: LinearProgressIndicator(value: 0.5, minHeight: 8),
          ),
        ),
        const SizedBox(width: 12),
        const Text('1 / 2', style: TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    required this.avatar,
    required this.selected,
    required this.onTap,
  });

  final String avatar;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? HifzuPalette.lavender : const Color(0xFFF8F6FC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? HifzuPalette.purple : const Color(0xFFE8E2F1),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(avatar, style: const TextStyle(fontSize: 25)),
      ),
    );
  }
}
