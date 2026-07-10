import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/auth/presentation/widgets/auth_ui.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

class SurahDetailPage extends ConsumerWidget {
  const SurahDetailPage({required this.surahId, this.surah, super.key});

  final String surahId;
  final Surah? surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        title: surah == null
            ? const Text('Al-Quran')
            : QuranText(
                surah!.nameArabic,
                size: QuranTextSize.preview,
                textAlign: TextAlign.center,
              ),
        actions: const [HifzuHomeButton()],
      ),
      body: AuthBackground(
        child: SafeArea(
          top: false,
          child: surah == null
              ? _ResolvedSurah(surahId: surahId)
              : _AyahList(surah: surah!),
        ),
      ),
    );
  }
}

class _ResolvedSurah extends ConsumerWidget {
  const _ResolvedSurah({required this.surahId});

  final String surahId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(surahsProvider)
        .when(
          loading: () => const Center(child: HifzuLoadingIndicator()),
          error: (error, _) => HifzuEmptyState(
            icon: Icons.menu_book_outlined,
            title: 'Surah tidak dapat dimuatkan',
            body: _friendlyError(error),
            ctaLabel: 'Cuba semula',
            onCtaPressed: () => ref.invalidate(surahsProvider),
          ),
          data: (surahs) {
            final surah = surahs
                .where((item) => item.id == surahId)
                .firstOrNull;
            if (surah == null) {
              return const HifzuEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'Surah tidak ditemui',
                body: 'Sila kembali dan pilih surah semula.',
              );
            }
            return _AyahList(surah: surah);
          },
        );
  }
}

class _AyahList extends ConsumerWidget {
  const _AyahList({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(surahAyahsProvider(surah))
        .when(
          loading: () => const Center(child: HifzuLoadingIndicator()),
          error: (error, _) => HifzuEmptyState(
            icon: Icons.menu_book_outlined,
            title: 'Ayat tidak dapat dimuatkan',
            body: _friendlyError(error),
            ctaLabel: 'Cuba semula',
            onCtaPressed: () => ref.invalidate(surahAyahsProvider(surah)),
          ),
          data: (ayahs) => ayahs.isEmpty
              ? const HifzuEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'Tiada ayat ditemui',
                  body: 'Kandungan surah belum tersedia.',
                )
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _SurahHeader(surah: surah)),
                    if (surah.number != 9)
                      const SliverToBoxAdapter(child: _BasmalaCard()),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        HifzuSpacing.lg,
                        0,
                        HifzuSpacing.lg,
                        HifzuSpacing.xxl,
                      ),
                      sliver: SliverList.separated(
                        itemCount: ayahs.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: HifzuSpacing.sm),
                        itemBuilder: (context, index) =>
                            _AyahCard(ayah: ayahs[index]),
                      ),
                    ),
                  ],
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

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: HifzuCard.soft(
        child: Column(
          children: [
            Semantics(
              header: true,
              label: 'Surah ${surah.name}',
              child: QuranText(
                surah.nameArabic,
                color: HifzuPalette.deepPurple,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: HifzuSpacing.sm),
            HifzuBadge(
              label: '${surah.number} · ${surah.ayahCount} ayat',
              tone: HifzuBadgeTone.info,
              semanticLabel:
                  'Surah nombor ${surah.number}, ${surah.ayahCount} ayat',
            ),
          ],
        ),
      ),
    );
  }
}

class _BasmalaCard extends StatelessWidget {
  const _BasmalaCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HifzuSpacing.lg,
        0,
        HifzuSpacing.lg,
        HifzuSpacing.sm,
      ),
      child: HifzuCard(
        padding: const EdgeInsets.symmetric(
          horizontal: HifzuSpacing.lg,
          vertical: HifzuSpacing.md,
        ),
        child: Semantics(
          label: 'Basmala',
          child: const QuranText(
            // Uthmani Mushaf form: Alef Wasla (ٱ / U+0671) on both occurrences
            // of 'al-', tatweel+superscript-alif (ـٰ) on al-Rahmaan.
            'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
            textAlign: TextAlign.center,
            size: QuranTextSize.preview,
          ),
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({required this.ayah});

  final Ayah ayah;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: HifzuBadge(
              label: '${ayah.number}',
              tone: HifzuBadgeTone.info,
              semanticLabel: 'Ayat ${ayah.number}',
            ),
          ),
          const SizedBox(height: HifzuSpacing.md),
          Semantics(
            label: 'Ayat ${ayah.number}',
            child: QuranText(ayah.text, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
