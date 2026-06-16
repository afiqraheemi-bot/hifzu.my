import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/premium/data/datasources/premium_remote_data_source.dart';
import 'package:hifzu_mobile/features/premium/domain/entities/subscription.dart';
import 'package:hifzu_mobile/features/premium/domain/repositories/premium_repository.dart';

class PremiumRepositoryImpl implements PremiumRepository {
  PremiumRepositoryImpl(this._remote);
  final PremiumRemoteDataSource _remote;
  @override
  Future<Subscription?> getSubscription() => _remote.getSubscription();
}

final premiumRepositoryProvider = Provider<PremiumRepository>((ref) {
  return PremiumRepositoryImpl(PremiumRemoteDataSource(ref.watch(dioProvider)));
});
