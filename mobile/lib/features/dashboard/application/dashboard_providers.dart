import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';

final dashboardProvider = FutureProvider.family<DashboardSummary, String>(
  (ref, childId) =>
      ref.watch(dashboardRepositoryProvider).getDashboard(childId),
);
