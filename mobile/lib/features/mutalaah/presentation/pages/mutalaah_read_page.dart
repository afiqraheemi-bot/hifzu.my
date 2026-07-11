import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_args.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';

class MutalaahReadPage extends ConsumerWidget {
  const MutalaahReadPage({required this.surahId, this.surah, super.key});

  final String surahId;
  final Surah? surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolvedSurah = surah;

    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        backgroundColor: HifzuPalette.cream,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => popOrGo(context, AppRoutes.dashboard),
        ),
        title: resolvedSurah == null
            ? const Text('Al-Quran')
            : QuranText(
                resolvedSurah.nameArabic,
                size: QuranTextSize.preview,
                textAlign: TextAlign.center,
              ),
        centerTitle: true,
        actions: const [HifzuHomeButton()],
      ),
      body: SafeArea(
        top: false,
        child: resolvedSurah == null
            ? _ResolvedSurahBody(surahId: surahId)
            : _AyahBody(surah: resolvedSurah),
      ),
    );
  }
}

class _ResolvedSurahBody extends ConsumerWidget {
  const _ResolvedSurahBody({required this.surahId});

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
            final surah = surahs.where((s) => s.id == surahId).firstOrNull;
            if (surah == null) {
              return const HifzuEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'Surah tidak ditemui',
                body: 'Sila kembali dan pilih surah semula.',
              );
            }
            return _AyahBody(surah: surah);
          },
        );
  }
}

class _AyahBody extends ConsumerWidget {
  const _AyahBody({required this.surah});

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
              : _AyahReader(surah: surah, ayahs: ayahs),
        );
  }
}

class _AyahReader extends StatelessWidget {
  const _AyahReader({required this.surah, required this.ayahs});

  final Surah surah;
  final List<Ayah> ayahs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _SurahHeader(surah: surah)),
              if (surah.number != 9)
                const SliverToBoxAdapter(child: _BasmalaCard()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  HifzuSpacing.lg,
                  0,
                  HifzuSpacing.lg,
                  HifzuSpacing.lg,
                ),
                sliver: SliverList.separated(
                  itemCount: ayahs.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: HifzuSpacing.sm),
                  itemBuilder: (context, index) =>
                      _AyahCard(surah: surah, ayahs: ayahs, index: index),
                ),
              ),
            ],
          ),
        ),
        _StartHafazanBar(surah: surah),
      ],
    );
  }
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
  const _AyahCard({
    required this.surah,
    required this.ayahs,
    required this.index,
  });

  final Surah surah;
  final List<Ayah> ayahs;
  final int index;

  Ayah get ayah => ayahs[index];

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
          const SizedBox(height: HifzuSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HifzuButton.secondary(
              key: ValueKey('mutalaah-ai-${ayah.id}'),
              label: 'Baca dengan AI',
              semanticLabel: 'Baca ayat ${ayah.number} dengan AI',
              icon: const Icon(Icons.mic_none_rounded),
              onPressed: () => _openLiveSequence(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openLiveSequence(BuildContext context) async {
    var currentIndex = index;
    while (context.mounted && currentIndex < ayahs.length) {
      final currentAyah = ayahs[currentIndex];
      final hasNext = currentIndex < ayahs.length - 1;
      final result = await context.push<String>(
        AppRoutes.liveRecitation,
        extra: LiveRecitationArgs(
          targetText: currentAyah.text,
          surahNumber: surah.number,
          surahName: surah.name,
          ayahNumber: currentAyah.number,
          hasNextAyah: hasNext,
          mode: LiveRecitationMode.mutalaah,
        ),
      );
      if (result == null ||
          !result.startsWith(LiveRecitationPage.nextResultPrefix) ||
          !hasNext) {
        return;
      }
      currentIndex += 1;
    }
  }
}

class _StartHafazanBar extends StatelessWidget {
  const _StartHafazanBar({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          HifzuSpacing.lg,
          HifzuSpacing.sm,
          HifzuSpacing.lg,
          HifzuSpacing.md,
        ),
        child: HifzuButton.primary(
          label: 'Pilih Sasaran Hafazan',
          icon: const Icon(Icons.auto_stories_rounded),
          onPressed: () => context.go(AppRoutes.createMission),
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
