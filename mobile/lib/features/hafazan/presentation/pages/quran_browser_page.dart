import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

class QuranBrowserPage extends ConsumerWidget {
  const QuranBrowserPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        title: const Text('Al-Quran'),
        leading: IconButton(
          tooltip: 'Kembali ke Home',
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: AuthBackground(
        child: SafeArea(
          top: false,
          child: AsyncValueView(
            value: ref.watch(surahsProvider),
            onRetry: () => ref.invalidate(surahsProvider),
            data: (surahs) => ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                HifzuSpacing.lg,
                HifzuSpacing.md,
                HifzuSpacing.lg,
                HifzuSpacing.xxl,
              ),
              itemCount: surahs.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: HifzuSpacing.md),
                    child: _QuranBrowserHeader(),
                  );
                }
                final surah = surahs[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
                  child: _SurahTile(
                    surah: surah,
                    onTap: () =>
                        context.push('/quran/surahs/${surah.id}', extra: surah),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _QuranBrowserHeader extends StatelessWidget {
  const _QuranBrowserHeader();

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      color: HifzuPalette.softPurple,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(HifzuRadii.md),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: HifzuPalette.deepPurple,
            ),
          ),
          const SizedBox(width: HifzuSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Senarai Surah',
                  style: TextStyle(
                    color: HifzuPalette.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: HifzuSpacing.xs),
                Text(
                  'Baca dan semak semua surah Al-Quran.',
                  style: TextStyle(color: HifzuPalette.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(HifzuSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: HifzuPalette.softPurple,
                borderRadius: BorderRadius.circular(HifzuRadii.md),
              ),
              child: Text(
                '${surah.number}',
                style: const TextStyle(
                  color: HifzuPalette.deepPurple,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: HifzuSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.nameArabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: HifzuTypography.ayahPreview(
                      color: HifzuPalette.deepPurple,
                    ).copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: HifzuSpacing.xs),
                  Text(
                    surah.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: HifzuPalette.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: HifzuSpacing.xs),
                  Text(
                    '${surah.ayahCount} ayat',
                    style: const TextStyle(
                      color: HifzuPalette.muted,
                      fontSize: 12,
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
