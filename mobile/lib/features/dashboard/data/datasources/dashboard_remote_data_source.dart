import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';

class DashboardRemoteDataSource {
  DashboardRemoteDataSource(this._dio);
  final Dio _dio;
  Future<DashboardSummary> getDashboard(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/dashboard',
    );
    return DashboardSummary.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
