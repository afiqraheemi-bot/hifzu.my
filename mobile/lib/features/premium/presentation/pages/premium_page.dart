import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/features/premium/application/premium_providers.dart';

class PremiumPage extends ConsumerWidget {
  const PremiumPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hifzu Premium')),
      body: AsyncValueView(
        value: ref.watch(subscriptionProvider),
        data: (subscription) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                subscription == null
                    ? 'Help every child stay consistent'
                    : subscription.planCode,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const Text('Smart Murajaah planning'),
              const Text('Full parent insights'),
              const Text('Flexible custom missions'),
              const Spacer(),
              FilledButton(
                onPressed: () {},
                child: Text(
                  subscription == null
                      ? 'Start Premium'
                      : 'Manage Subscription',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
