import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/premium/data/repositories/premium_repository_impl.dart';
import 'package:hifzu_mobile/features/premium/domain/entities/subscription.dart';

final subscriptionProvider = FutureProvider<Subscription?>((ref) {
  return ref.watch(premiumRepositoryProvider).getSubscription();
});
