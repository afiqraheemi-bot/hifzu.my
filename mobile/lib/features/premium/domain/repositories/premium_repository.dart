import 'package:hifzu_mobile/features/premium/domain/entities/subscription.dart';

abstract interface class PremiumRepository {
  Future<Subscription?> getSubscription();
}
