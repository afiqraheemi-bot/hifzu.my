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

class MutalaahPage extends ConsumerWidget {
  const MutalaahPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: HifzuPalette.cream,
      appBar: AppBar(
        backgroundColor: HifzuPalette.cream,
        title: const Text('Mutalaah'),
        elevation: 0,
        actions: const [HifzuHomeButton()],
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
                : _SurahList(surahs: surahs),
          ),
    );
  }
}

class _SurahList extends StatefulWidget {
  const _SurahList({required this.surahs});

  final List<Surah> surahs;

  @override
  State<_SurahList> createState() => _SurahListState();
}

class _SurahListState extends State<_SurahList> {
  int? _selectedJuz;

  @override
  Widget build(BuildContext context) {
    final displayedSurahs = _selectedJuz == null
        ? widget.surahs
        : _surahsForJuz(widget.surahs, _selectedJuz!);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        HifzuSpacing.lg,
        HifzuSpacing.sm,
        HifzuSpacing.lg,
        HifzuSpacing.xxl,
      ),
      itemCount: displayedSurahs.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: HifzuSpacing.md),
            child: _MutalaahHeader(
              selectedJuz: _selectedJuz,
              onJuzSelected: (juz) => setState(() => _selectedJuz = juz),
              onClearJuz: () => setState(() => _selectedJuz = null),
            ),
          );
        }
        if (index == 1) {
          return Padding(
            padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
            child: HifzuSectionHeader(
              title: _selectedJuz == null ? 'Pilih Surah' : 'Juz $_selectedJuz',
              subtitle: _selectedJuz == null
                  ? 'Buka mana-mana surah untuk mutalaah.'
                  : 'Surah yang bermula dalam lingkungan Juz $_selectedJuz.',
            ),
          );
        }
        final surah = displayedSurahs[index - 2];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: HifzuSpacing.sm),
              child: _SurahTile(
                surah: surah,
                onTap: () => context.push(
                  AppRoutes.mutalaahSurahPath(surah.id),
                  extra: surah,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Surah> _surahsForJuz(List<Surah> surahs, int juz) {
    final start = _juzStarts[juz - 1].surahNumber;
    final end = juz == 30 ? 115 : _juzStarts[juz].surahNumber;
    return surahs
        .where((surah) => surah.number >= start && surah.number < end)
        .toList();
  }
}

class _MutalaahHeader extends StatelessWidget {
  const _MutalaahHeader({
    required this.selectedJuz,
    required this.onJuzSelected,
    required this.onClearJuz,
  });

  final int? selectedJuz;
  final ValueChanged<int> onJuzSelected;
  final VoidCallback onClearJuz;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HifzuCard.soft(
          padding: const EdgeInsets.all(HifzuSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: HifzuPalette.softPurple,
                  borderRadius: BorderRadius.circular(HifzuRadii.md),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: HifzuPalette.deepPurple,
                  size: 28,
                ),
              ),
              const SizedBox(width: HifzuSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mutalaah',
                      style: TextStyle(
                        color: HifzuPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: HifzuSpacing.xs),
                    Text(
                      'Baca sambil melihat Mushaf sebelum memilih sasaran hafazan.',
                      style: TextStyle(color: HifzuPalette.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HifzuSpacing.md),
        _JuzNavigator(
          selectedJuz: selectedJuz,
          onJuzSelected: onJuzSelected,
          onClearJuz: onClearJuz,
        ),
      ],
    );
  }
}

class _JuzNavigator extends StatelessWidget {
  const _JuzNavigator({
    required this.selectedJuz,
    required this.onJuzSelected,
    required this.onClearJuz,
  });

  final int? selectedJuz;
  final ValueChanged<int> onJuzSelected;
  final VoidCallback onClearJuz;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: HifzuSectionHeader(
                  title: 'Navigasi Juz',
                  subtitle: 'Pilih juz atau terus pilih surah.',
                ),
              ),
              if (selectedJuz != null)
                HifzuButton.ghost(label: 'Semua', onPressed: onClearJuz),
            ],
          ),
          const SizedBox(height: HifzuSpacing.sm),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _juzStarts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: HifzuSpacing.xs),
              itemBuilder: (context, index) {
                final juz = index + 1;
                return HifzuChip(
                  label: 'Juz $juz',
                  selected: selectedJuz == juz,
                  onSelected: (_) => onJuzSelected(juz),
                );
              },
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

String _friendlyError(Object error) {
  final raw = error.toString();
  if (raw.contains('DioException') ||
      raw.contains('SocketException') ||
      raw.startsWith('Exception:')) {
    return 'Ralat berlaku. Sila cuba semula.';
  }
  return raw;
}

const _juzStarts = <_JuzStart>[
  _JuzStart(1, 1),
  _JuzStart(2, 2),
  _JuzStart(3, 2),
  _JuzStart(4, 3),
  _JuzStart(5, 4),
  _JuzStart(6, 4),
  _JuzStart(7, 5),
  _JuzStart(8, 6),
  _JuzStart(9, 7),
  _JuzStart(10, 8),
  _JuzStart(11, 9),
  _JuzStart(12, 11),
  _JuzStart(13, 12),
  _JuzStart(14, 15),
  _JuzStart(15, 17),
  _JuzStart(16, 18),
  _JuzStart(17, 21),
  _JuzStart(18, 23),
  _JuzStart(19, 25),
  _JuzStart(20, 27),
  _JuzStart(21, 29),
  _JuzStart(22, 33),
  _JuzStart(23, 36),
  _JuzStart(24, 39),
  _JuzStart(25, 41),
  _JuzStart(26, 46),
  _JuzStart(27, 51),
  _JuzStart(28, 58),
  _JuzStart(29, 67),
  _JuzStart(30, 78),
];

class _JuzStart {
  const _JuzStart(this.juz, this.surahNumber);

  final int juz;
  final int surahNumber;
}
