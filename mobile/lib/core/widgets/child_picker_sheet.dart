import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';

/// Shows a modal bottom sheet for selecting or adding a child profile.
///
/// [parentContext] is the context from the calling screen — used for
/// GoRouter navigation so the sheet can push to Create Child while
/// guaranteeing the router is reachable.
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

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.35,
      maxChildSize: 0.85,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: HifzuPalette.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(HifzuRadii.xl),
          ),
        ),
        child: Column(
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.symmetric(vertical: HifzuSpacing.md),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: HifzuPalette.border,
                  borderRadius: BorderRadius.circular(HifzuRadii.pill),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HifzuSpacing.xl,
                0,
                HifzuSpacing.xl,
                HifzuSpacing.md,
              ),
              child: Row(
                children: [
                  Text(
                    'Pelajar',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: HifzuPalette.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Tutup',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: children.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (e, _) => Center(child: Text(e.toString())),
                data: (items) => ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(
                    vertical: HifzuSpacing.sm,
                  ),
                  children: [
                    ...items.map(
                      (child) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: HifzuSpacing.xl,
                          vertical: HifzuSpacing.xs,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: HifzuPalette.softPurple,
                          foregroundColor: HifzuPalette.purple,
                          child: Text(
                            child.name.isNotEmpty
                                ? child.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(
                          child.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${child.totalXp} XP',
                          style: const TextStyle(
                            color: HifzuPalette.muted,
                            fontSize: 13,
                          ),
                        ),
                        trailing: selectedId == child.id
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: HifzuPalette.purple,
                              )
                            : null,
                        onTap: () {
                          ref
                              .read(selectedChildProvider.notifier)
                              .select(child.id);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const Divider(
                      height: HifzuSpacing.md,
                      indent: HifzuSpacing.xl,
                      endIndent: HifzuSpacing.xl,
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: HifzuSpacing.xl,
                        vertical: HifzuSpacing.xs,
                      ),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: HifzuPalette.softPurple,
                          borderRadius: BorderRadius.circular(HifzuRadii.pill),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: HifzuPalette.purple,
                        ),
                      ),
                      title: const Text(
                        'Tambah pelajar',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: HifzuPalette.purple,
                        ),
                      ),
                      onTap: onAddChild,
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).padding.bottom +
                          HifzuSpacing.lg,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
