import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote);
  final DashboardRemoteDataSource _remote;
  @override
  Future<DashboardSummary> getDashboard(String childId) =>
      _remote.getDashboard(childId);
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    DashboardRemoteDataSource(ref.watch(dioProvider)),
  );
});
