import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_empty_state.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/surah_hafalan_group.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';

class BankHafazanPage extends ConsumerWidget {
  const BankHafazanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Senarai Hafalan')),
      body: const BankHafazanContent(),
    );
  }
}

class BankHafazanContent extends ConsumerWidget {
  const BankHafazanContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildProvider);
    return childId == null
        ? const Center(child: Text('Select a child first.'))
        : AsyncValueView(
            value: ref.watch(bankEntriesProvider(childId)),
            onRetry: () => ref.invalidate(bankEntriesProvider(childId)),
            data: (entries) {
              final groups = SurahHafalanGroup.fromEntries(entries);
              if (groups.isEmpty) {
                return const HifzuEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'Belum ada hafalan.',
                  message:
                      'Ayat yang selesai dipelajari akan muncul di sini mengikut surah.',
                );
              }

              return HifzuPage(
                child: ListView.separated(
                  padding: HifzuPageInsets.list,
                  itemCount: groups.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: HifzuSpacing.md),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _BankHeader(
                        surahCount: groups.length,
                        ayahCount: entries.length,
                      );
                    }
                    return _SurahCard(group: groups[index - 1]);
                  },
                ),
              );
            },
          );
  }
}

class _BankHeader extends StatelessWidget {
  const _BankHeader({required this.surahCount, required this.ayahCount});

  final int surahCount;
  final int ayahCount;

  @override
  Widget build(BuildContext context) {
    return HifzuHeroCard(
      padding: const EdgeInsets.all(HifzuSpacing.xl),
      child: Row(
        children: [
          const Icon(Icons.bookmark_added_rounded, size: 34),
          const SizedBox(width: HifzuSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$surahCount surah',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$ayahCount ayat telah direkodkan',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahCard extends StatelessWidget {
  const _SurahCard({required this.group});

  final SurahHafalanGroup group;

  @override
  Widget build(BuildContext context) {
    return HifzuCard(
      key: ValueKey('surah-card-${group.number}'),
      padding: const EdgeInsets.all(HifzuSpacing.lg),
      onTap: () => context.push(
        AppRoutes.murajaahSurahPath(group.surahId),
        extra: group,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: HifzuPalette.softPurple,
                  borderRadius: BorderRadius.circular(HifzuRadii.md),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: HifzuPalette.purple,
                ),
              ),
              const SizedBox(width: HifzuSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: HifzuPalette.ink,
                      ),
                    ),
                    Text(
                      '${group.entries.length}/${group.totalAyahs} ayat · ${group.rangeLabel}',
                      style: const TextStyle(color: HifzuPalette.muted),
                    ),
                  ],
                ),
              ),
              HifzuStatusPill(
                label: group.highestStatusLabel,
                tone: group.statusTone,
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.md),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Purata retensi',
                  value: group.averageRetention == null
                      ? 'Baru'
                      : '${group.averageRetention!.round()}%',
                ),
              ),
              const SizedBox(width: HifzuSpacing.sm),
              Expanded(
                child: _SummaryItem(
                  label: 'Murajaah seterusnya',
                  value: group.nextRevisionLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: HifzuSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.push(
                AppRoutes.murajaahSurahPath(group.surahId),
                extra: group,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(
                group.nextRevisionLabel == 'Perlu diulang'
                    ? 'Ulang surah'
                    : 'Buka surah',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(HifzuSpacing.md),
      decoration: BoxDecoration(
        color: HifzuPalette.surfaceAlt,
        borderRadius: BorderRadius.circular(HifzuRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: HifzuPalette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
