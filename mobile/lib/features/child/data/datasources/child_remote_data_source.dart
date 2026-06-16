import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';

class ChildRemoteDataSource {
  ChildRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Child>> getChildren() async {
    final response = await _dio.get<Map<String, dynamic>>('/children');
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => Child.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Child> createChild({
    required String name,
    required String learningLevel,
    required DateTime dateOfBirth,
    required String gender,
    String? avatarUrl,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/children',
      data: {
        'name': name,
        'learning_level': learningLevel,
        'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
        'gender': gender,
        'avatar_url': ?avatarUrl,
      },
    );
    return Child.fromJson(response.data!['data'] as Map<String, dynamic>);
  }
}
