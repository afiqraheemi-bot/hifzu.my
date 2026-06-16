import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';

/// Invisible routing page — automatically selects the right child and
/// redirects to Dashboard (or Create Child if no children exist yet).
/// Users never interact with this page directly.
class ChildPage extends ConsumerStatefulWidget {
  const ChildPage({super.key});

  @override
  ConsumerState<ChildPage> createState() => _ChildPageState();
}

class _ChildPageState extends ConsumerState<ChildPage> {
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    // If children are already cached, redirect immediately after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final children = ref.read(childrenProvider);
      if (children.hasValue) _redirect(children.requireValue);
    });
  }

  Future<void> _redirect(List<Child> children) async {
    if (_redirected || !mounted) return;
    _redirected = true;

    if (children.isEmpty) {
      context.go(AppRoutes.createChild);
      return;
    }

    // Restore the last-used child, falling back to the first child.
    // Wrapped in try-catch: FlutterSecureStorage throws in test environments
    // where the platform channel is not wired up.
    String? lastId;
    try {
      lastId = await ref.read(tokenStorageProvider).readSelectedChildId();
    } catch (_) {
      // Storage unavailable — fall back to first child.
    }
    if (!mounted) return;

    final selected = children.any((c) => c.id == lastId)
        ? lastId!
        : children.first.id;
    ref.read(selectedChildProvider.notifier).select(selected);
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    // Listen for children loading after the initial frame.
    ref.listen(childrenProvider, (_, next) {
      if (next.hasValue) _redirect(next.requireValue);
    });

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
