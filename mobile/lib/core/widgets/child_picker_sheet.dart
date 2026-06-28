import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';

void showChildPickerSheet(BuildContext parentContext, WidgetRef ref) {
  showModalBottomSheet<void>(
    context: parentContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ChildPickerSheet(
      onAddChild: () {
        Navigator.of(sheetContext).pop();
        parentContext.go(AppRoutes.createChild);
      },
    ),
  );
}

class _ChildPickerSheet extends ConsumerWidget {
  const _ChildPickerSheet({required this.onAddChild});

  final VoidCallback onAddChild;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final listHeight = viewportHeight * 0.34;

    return FractionallySizedBox(
      heightFactor: 0.6,
      alignment: Alignment.bottomCenter,
      child: HifzuBottomSheet(
        title: 'Pilih Pelajar',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pilih profil untuk meneruskan hafazan',
              style: TextStyle(
                color: HifzuPalette.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: HifzuSpacing.md),
            SizedBox(
              height: listHeight,
              child: children.when(
                loading: () => const Center(child: HifzuLoadingIndicator()),
                error: (_, _) => const HifzuEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Profil tidak dapat dimuatkan',
                  body: 'Ralat berlaku. Sila cuba semula.',
                ),
                data: (items) => items.isEmpty
                    ? const HifzuEmptyState(
                        icon: Icons.person_add_alt_rounded,
                        title: 'Tiada pelajar',
                        body: 'Tambah profil pelajar untuk mula hafazan.',
                      )
                    : ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: HifzuSpacing.sm),
                        itemBuilder: (context, index) {
                          final child = items[index];
                          return _ChildRow(
                            child: child,
                            selected: selectedId == child.id,
                            mission: ref.watch(activeMissionProvider(child.id)),
                            onTap: () {
                              ref
                                  .read(selectedChildProvider.notifier)
                                  .select(child.id);
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
        actions: [
          HifzuButton.outline(
            label: 'Tambah pelajar',
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Tambah profil pelajar',
            onPressed: onAddChild,
          ),
        ],
      ),
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({
    required this.child,
    required this.selected,
    required this.mission,
    required this.onTap,
  });

  final Child child;
  final bool selected;
  final AsyncValue<Mission?> mission;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: selected
          ? '${child.name}, pelajar dipilih'
          : 'Pilih pelajar ${child.name}',
      child: SizedBox(
        height: 72,
        child: HifzuCard(
          variant: selected ? HifzuCardVariant.soft : HifzuCardVariant.standard,
          padding: const EdgeInsets.symmetric(horizontal: HifzuSpacing.md),
          onTap: onTap,
          semanticLabel: selected
              ? '${child.name}, pelajar dipilih'
              : 'Pilih pelajar ${child.name}',
          child: Row(
            children: [
              HifzuStudentAvatar(
                name: child.name,
                imageUrl: child.avatarUrl,
                selected: selected,
                size: 48,
              ),
              const SizedBox(width: HifzuSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HifzuPalette.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: HifzuSpacing.xs),
                    Text(
                      _missionLabel(mission),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HifzuPalette.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: HifzuSpacing.sm),
                const HifzuBadge(
                  label: 'Dipilih',
                  tone: HifzuBadgeTone.info,
                  icon: Icons.check_rounded,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _missionLabel(AsyncValue<Mission?> mission) {
    return mission.maybeWhen(
      data: (value) {
        final target = value?.surahs.isEmpty ?? true
            ? null
            : value!.surahs.first;
        if (target == null) return 'Sedia untuk hafazan';
        return 'Misi: ${target.name} ${target.startAyah}-${target.endAyah}';
      },
      loading: () => 'Memuat misi...',
      orElse: () => 'Sedia untuk hafazan',
    );
  }
}
