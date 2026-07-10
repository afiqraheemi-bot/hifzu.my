import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/features/bank_hafazan/presentation/pages/bank_hafazan_page.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';

class MurajaahPage extends ConsumerWidget {
  const MurajaahPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(selectedChildProvider);
    final summary = childId != null
        ? ref.watch(dashboardProvider(childId)).asData?.value
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Murajaah'),
        actions: [
          if (summary != null && summary.dueMurajaah > 0)
            Padding(
              padding: const EdgeInsets.only(right: HifzuSpacing.md),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: HifzuPalette.warning,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: HifzuSpacing.md,
                    vertical: HifzuSpacing.xs,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => context.go(AppRoutes.murajaahSession),
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: Text('${summary.dueMurajaah} perlu disemak'),
              ),
            ),
          const HifzuHomeButton(),
        ],
      ),
      body: const BankHafazanContent(),
    );
  }
}
