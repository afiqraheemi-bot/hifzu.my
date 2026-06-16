import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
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
      appBar: AppBar(title: Text(surah?.nameArabic ?? 'Al-Quran')),
      body: AuthBackground(
        child: SafeArea(
          top: false,
          child: surah == null
              ? AsyncValueView(
                  value: ref.watch(surahsProvider),
                  onRetry: () => ref.invalidate(surahsProvider),
                  data: (surahs) {
                    final surah = surahs
                        .where((item) => item.id == surahId)
                        .firstOrNull;
                    if (surah == null) {
                      return const Center(child: Text('Surah not found.'));
                    }
                    return _AyahList(surah: surah);
                  },
                )
              : _AyahList(surah: surah!),
        ),
      ),
    );
  }
}

class _AyahList extends ConsumerWidget {
  const _AyahList({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(surahAyahsProvider(surah)),
      onRetry: () => ref.invalidate(surahAyahsProvider(surah)),
      data: (ayahs) => CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _SurahHeader(surah: surah)),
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
              itemBuilder: (context, index) => _AyahCard(ayah: ayahs[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(HifzuSpacing.lg),
      padding: const EdgeInsets.all(HifzuSpacing.xxl),
      decoration: BoxDecoration(
        color: HifzuPalette.deepPurple,
        borderRadius: BorderRadius.circular(HifzuRadii.xl),
      ),
      child: Column(
        children: [
          Text(
            surah.nameArabic,
            textDirection: TextDirection.rtl,
            style: HifzuTypography.ayah(color: Colors.white, size: 34),
          ),
          const SizedBox(height: HifzuSpacing.sm),
          Text(
            '${surah.number} · ${surah.ayahCount} ayat',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
            child: CircleAvatar(
              radius: 16,
              backgroundColor: HifzuPalette.softPurple,
              foregroundColor: HifzuPalette.deepPurple,
              child: Text(
                '${ayah.number}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: HifzuSpacing.md),
          Text(
            ayah.text,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: HifzuTypography.ayah(size: 30),
          ),
        ],
      ),
    );
  }
}
