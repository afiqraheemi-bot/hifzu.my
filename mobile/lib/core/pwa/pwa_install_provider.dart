import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';

final pwaInstallServiceProvider = Provider<PwaInstallService>(
  (ref) => createPwaInstallService(),
);

final pwaInstallStateProvider = StreamProvider<PwaInstallState>((ref) {
  final service = ref.watch(pwaInstallServiceProvider);
  return service.changes;
});

PwaInstallState currentPwaInstallState(WidgetRef ref) {
  final service = ref.watch(pwaInstallServiceProvider);
  return ref
      .watch(pwaInstallStateProvider)
      .maybeWhen(data: (state) => state, orElse: () => service.state);
}
