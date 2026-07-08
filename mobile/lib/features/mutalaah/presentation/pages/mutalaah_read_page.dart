import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/feature_flags.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';

class MutalaahReadPage extends ConsumerWidget {
  const MutalaahReadPage({
    required this.surahId,
    this.surah,
    this.liveRecitationEnabled = FeatureFlags.liveRecitation,
    super.key,
  });

  final String surahId;
  final Surah? surah;
  final bool liveRecitationEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolvedSurah = surah;

    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        backgroundColor: HifzuPalette.cream,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali ke Home',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(AppRoutes.dashboard),
        ),
        title: resolvedSurah == null
            ? const Text('Al-Quran')
            : QuranText(
                resolvedSurah.nameArabic,
                size: QuranTextSize.preview,
                textAlign: TextAlign.center,
              ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: resolvedSurah == null
            ? _ResolvedSurahBody(
                surahId: surahId,
                liveRecitationEnabled: liveRecitationEnabled,
              )
            : _AyahBody(
                surah: resolvedSurah,
                liveRecitationEnabled: liveRecitationEnabled,
              ),
      ),
    );
  }
}

class _ResolvedSurahBody extends ConsumerWidget {
  const _ResolvedSurahBody({
    required this.surahId,
    required this.liveRecitationEnabled,
  });

  final String surahId;
  final bool liveRecitationEnabled;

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
            return _AyahBody(
              surah: surah,
              liveRecitationEnabled: liveRecitationEnabled,
            );
          },
        );
  }
}

class _AyahBody extends ConsumerWidget {
  const _AyahBody({required this.surah, required this.liveRecitationEnabled});

  final Surah surah;
  final bool liveRecitationEnabled;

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
              : _AyahReader(
                  surah: surah,
                  ayahs: ayahs,
                  liveRecitationEnabled: liveRecitationEnabled,
                ),
        );
  }
}

class _AyahReader extends StatelessWidget {
  const _AyahReader({
    required this.surah,
    required this.ayahs,
    required this.liveRecitationEnabled,
  });

  final Surah surah;
  final List<Ayah> ayahs;
  final bool liveRecitationEnabled;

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
                  itemBuilder: (context, index) => _AyahCard(
                    surah: surah,
                    ayah: ayahs[index],
                    liveRecitationEnabled: liveRecitationEnabled,
                  ),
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
    required this.ayah,
    required this.liveRecitationEnabled,
  });

  final Surah surah;
  final Ayah ayah;
  final bool liveRecitationEnabled;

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
          if (liveRecitationEnabled) ...[
            const SizedBox(height: HifzuSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _CompactAiAction(
                onPressed: () => context.push(
                  AppRoutes.liveRecitation,
                  extra: <String, dynamic>{
                    'targetText': ayah.text,
                    'surahName': surah.name,
                    'ayahNumber': ayah.number,
                    'mode': LiveRecitationMode.mutalaah.name,
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompactAiAction extends StatelessWidget {
  const _CompactAiAction({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Baca Dengan AI',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(HifzuRadii.pill),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(HifzuRadii.pill),
          child: Ink(
            height: 36,
            padding: const EdgeInsetsDirectional.only(
              start: HifzuSpacing.sm,
              end: HifzuSpacing.md,
            ),
            decoration: BoxDecoration(
              color: HifzuPalette.surfaceAlt,
              borderRadius: BorderRadius.circular(HifzuRadii.pill),
              border: Border.all(color: HifzuPalette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.mic_none_rounded,
                  size: 16,
                  color: HifzuPalette.deepPurple,
                ),
                const SizedBox(width: HifzuSpacing.xs),
                Text(
                  'Baca Dengan AI',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: HifzuPalette.deepPurple,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
