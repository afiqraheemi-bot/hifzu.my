import 'dart:async';

import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';

PwaInstallService createPlatformPwaInstallService() => _NoopPwaInstallService();

class _NoopPwaInstallService implements PwaInstallService {
  final _controller = StreamController<PwaInstallState>.broadcast();

  @override
  PwaInstallState get state => const PwaInstallState.hidden();

  @override
  Stream<PwaInstallState> get changes => _controller.stream;

  @override
  Future<PwaInstallResult> install() async => PwaInstallResult.unavailable;

  @override
  Future<void> dismiss() async {}
}
