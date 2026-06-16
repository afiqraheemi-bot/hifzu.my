import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/child/data/datasources/child_remote_data_source.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';
import 'package:hifzu_mobile/features/child/domain/repositories/child_repository.dart';

class ChildRepositoryImpl implements ChildRepository {
  ChildRepositoryImpl(this._remote);
  final ChildRemoteDataSource _remote;

  @override
  Future<List<Child>> getChildren() => _remote.getChildren();

  @override
  Future<Child> createChild({
    required String name,
    required String learningLevel,
    required DateTime dateOfBirth,
    required String gender,
    String? avatarUrl,
  }) => _remote.createChild(
    name: name,
    learningLevel: learningLevel,
    dateOfBirth: dateOfBirth,
    gender: gender,
    avatarUrl: avatarUrl,
  );
}

final childRepositoryProvider = Provider<ChildRepository>((ref) {
  return ChildRepositoryImpl(ChildRemoteDataSource(ref.watch(dioProvider)));
});
