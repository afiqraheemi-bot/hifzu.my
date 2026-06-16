import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/premium/domain/entities/subscription.dart';

class PremiumRemoteDataSource {
  PremiumRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Subscription?> getSubscription() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/subscription');
      return Subscription.fromJson(
        response.data!['data'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
