import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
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
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return FractionallySizedBox(
      heightFactor: 0.6,
      alignment: Alignment.bottomCenter,
      child: Material(
        color: HifzuPalette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: HifzuSpacing.md),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: HifzuPalette.border,
                  borderRadius: BorderRadius.circular(HifzuRadii.pill),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HifzuSpacing.xl,
                  HifzuSpacing.lg,
                  HifzuSpacing.md,
                  HifzuSpacing.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pilih Pelajar',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: HifzuPalette.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: HifzuSpacing.xs),
                          const Text(
                            'Pilih profil untuk meneruskan hafazan',
                            style: TextStyle(
                              color: HifzuPalette.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Tutup',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: children.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text(error.toString())),
                  data: (items) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      HifzuSpacing.xl,
                      HifzuSpacing.xs,
                      HifzuSpacing.xl,
                      HifzuSpacing.md,
                    ),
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
              Padding(
                padding: EdgeInsets.fromLTRB(
                  HifzuSpacing.xl,
                  HifzuSpacing.sm,
                  HifzuSpacing.xl,
                  bottomPadding + HifzuSpacing.lg,
                ),
                child: OutlinedButton.icon(
                  onPressed: onAddChild,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah pelajar'),
                ),
              ),
            ],
          ),
        ),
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
    return Material(
      color: selected ? HifzuPalette.softPurple : HifzuPalette.surface,
      borderRadius: BorderRadius.circular(HifzuRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HifzuRadii.lg),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: HifzuSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HifzuRadii.lg),
            border: Border.all(
              color: selected ? HifzuPalette.lavender : HifzuPalette.border,
            ),
          ),
          child: Row(
            children: [
              _StudentAvatar(name: child.name),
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
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: HifzuPalette.purple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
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

class _StudentAvatar extends StatelessWidget {
  const _StudentAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HifzuPalette.purple, HifzuPalette.deepPurple],
        ),
        borderRadius: BorderRadius.circular(HifzuRadii.pill),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
    );
  }
}
