import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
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
      body: ref
          .watch(surahsProvider)
          .when(
            loading: () => const Center(child: HifzuLoadingIndicator()),
            error: (error, _) => HifzuEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Senarai surah tidak dapat dimuatkan',
              body: _friendlyError(error),
              ctaLabel: 'Cuba semula',
              onCtaPressed: () => ref.invalidate(surahsProvider),
            ),
            data: (surahs) => surahs.isEmpty
                ? const HifzuEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Tiada surah ditemui',
                    body: 'Senarai surah belum tersedia.',
                  )
                : ListView.builder(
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
                          onTap: () => context.push(
                            '/quran/surahs/${surah.id}',
                            extra: surah,
                          ),
                        ),
                      );
                    },
                  ),
          ),
    );
  }
}

String _friendlyError(Object error) {
  final raw = error.toString();
  if (raw.contains('DioException') ||
      raw.contains('SocketException') ||
      raw.startsWith('Exception:')) {
    return 'Ralat berlaku. Sila cuba semula.';
  }
  return raw;
}

class _QuranBrowserHeader extends StatelessWidget {
  const _QuranBrowserHeader();

  @override
  Widget build(BuildContext context) {
    return HifzuCard.hero(
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: HifzuPalette.surface.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(HifzuRadii.md),
            ),
            child: const SizedBox.square(
              dimension: 52,
              child: Icon(
                Icons.menu_book_rounded,
                color: HifzuPalette.surface,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: HifzuSpacing.lg),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Senarai Surah',
                  style: TextStyle(
                    color: HifzuPalette.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: HifzuSpacing.xs),
                Text(
                  'Baca dan semak semua surah Al-Quran.',
                  style: TextStyle(
                    color: HifzuPalette.surfaceAlt,
                    fontSize: 13,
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

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          'Buka Surah ${surah.name}, nombor ${surah.number}, ${surah.ayahCount} ayat',
      child: HifzuCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(HifzuSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HifzuChip(label: '${surah.number}', selected: true),
              const SizedBox(width: HifzuSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    QuranText(
                      surah.nameArabic,
                      size: QuranTextSize.preview,
                      color: HifzuPalette.deepPurple,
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
                    HifzuBadge(
                      label: '${surah.ayahCount} ayat',
                      tone: HifzuBadgeTone.info,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: HifzuPalette.muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
