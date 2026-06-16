import 'package:hifzu_mobile/features/child/domain/entities/child.dart';

abstract interface class ChildRepository {
  Future<List<Child>> getChildren();
  Future<Child> createChild({
    required String name,
    required String learningLevel,
    required DateTime dateOfBirth,
    required String gender,
    String? avatarUrl,
  });
}
