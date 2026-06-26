import 'package:hifzu_mobile/core/pwa/pwa_install_service_stub.dart'
    if (dart.library.js_interop) 'package:hifzu_mobile/core/pwa/pwa_install_service_web.dart';

enum PwaInstallMode { nativePrompt, iosInstructions }

enum PwaInstallResult { accepted, dismissed, unavailable }

class PwaInstallState {
  const PwaInstallState({
    required this.shouldShow,
    required this.isInstalled,
    this.mode,
  });

  const PwaInstallState.hidden()
    : shouldShow = false,
      isInstalled = false,
      mode = null;

  final bool shouldShow;
  final bool isInstalled;
  final PwaInstallMode? mode;
}

abstract interface class PwaInstallService {
  PwaInstallState get state;
  Stream<PwaInstallState> get changes;
  Future<PwaInstallResult> install();
  Future<void> dismiss();
}

PwaInstallService createPwaInstallService() =>
    createPlatformPwaInstallService();
