import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';
import 'package:hifzu_mobile/features/child/data/repositories/child_repository_impl.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';

final childrenProvider = FutureProvider<List<Child>>((ref) {
  return ref.watch(childRepositoryProvider).getChildren();
});

class SelectedChildController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String childId) {
    state = childId;
    // Persist so the next session auto-restores the same child.
    // Fire-and-forget: gracefully ignore storage errors (e.g. in tests).
    ref
        .read(tokenStorageProvider)
        .writeSelectedChildId(childId)
        .catchError((_) {});
  }
}

final selectedChildProvider =
    NotifierProvider<SelectedChildController, String?>(
      SelectedChildController.new,
    );

/// Derives the full [Child] object for the currently selected child.
/// Returns null while children are loading or no child is selected.
final selectedChildDataProvider = Provider<Child?>((ref) {
  final childId = ref.watch(selectedChildProvider);
  final children = ref.watch(childrenProvider).asData?.value;
  if (childId == null || children == null) return null;
  return children.where((c) => c.id == childId).firstOrNull;
});

class CreateChildController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Child?> create({
    required String name,
    required String learningLevel,
    required int age,
    required String gender,
    String? avatarUrl,
  }) async {
    Child? child;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      child = await ref
          .read(childRepositoryProvider)
          .createChild(
            name: name,
            learningLevel: learningLevel,
            dateOfBirth: DateTime(DateTime.now().year - age, 1, 1),
            gender: gender,
            avatarUrl: avatarUrl,
          );
      ref.read(selectedChildProvider.notifier).select(child!.id);
      ref.invalidate(childrenProvider);
    });
    return child;
  }
}

final createChildControllerProvider =
    AsyncNotifierProvider<CreateChildController, void>(
      CreateChildController.new,
    );
