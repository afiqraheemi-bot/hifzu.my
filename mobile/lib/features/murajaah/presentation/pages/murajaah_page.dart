import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/features/bank_hafazan/presentation/pages/bank_hafazan_page.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/murajaah/application/murajaah_providers.dart';

class MurajaahPage extends ConsumerWidget {
  const MurajaahPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Murajaah')),
      body: Column(
        children: [
          if (childId != null) _DueBanner(childId: childId),
          const Expanded(child: BankHafazanContent()),
        ],
      ),
    );
  }
}

/// Shows a "Start Review" card at the top of the Murajaah screen when
/// there are ayahs due today.  Hidden when the due queue is empty.
class _DueBanner extends ConsumerWidget {
  const _DueBanner({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(murajaahDueProvider(childId));

    return due.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            HifzuSpacing.lg,
            HifzuSpacing.md,
            HifzuSpacing.lg,
            0,
          ),
          child: HifzuHeroCard(
            padding: const EdgeInsets.all(HifzuSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(HifzuRadii.md),
                  ),
                  child: const Icon(
                    Icons.replay_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: HifzuSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${items.length} ayat perlu diulang',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const Text(
                        'Murajaah seterusnya sudah menunggu.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: HifzuSpacing.sm),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: HifzuPalette.deepPurple,
                  ),
                  onPressed: () => context.push(AppRoutes.murajaahSession),
                  child: const Text('Mula'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
