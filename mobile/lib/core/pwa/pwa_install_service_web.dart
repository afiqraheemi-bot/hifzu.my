import 'dart:async';
import 'dart:js_interop';

import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';
import 'package:web/web.dart' as web;

@JS('navigator.standalone')
external JSBoolean? get _navigatorStandalone;

extension type _BeforeInstallPromptEvent(JSObject _) implements web.Event {
  external JSPromise<JSAny?> prompt();
  external JSPromise<_InstallPromptChoice> get userChoice;
}

extension type _InstallPromptChoice(JSObject _) implements JSObject {
  external String? get outcome;
}

PwaInstallService createPlatformPwaInstallService() => _WebPwaInstallService();

class _WebPwaInstallService implements PwaInstallService {
  _WebPwaInstallService() {
    web.window.addEventListener(
      'beforeinstallprompt',
      _onBeforeInstallPrompt.toJS,
    );
    web.window.addEventListener('appinstalled', _onAppInstalled.toJS);
    _state = _computeState();
  }

  static const _dismissedUntilKey = 'hifzu_pwa_install_dismissed_until';

  final _controller = StreamController<PwaInstallState>.broadcast();
  _BeforeInstallPromptEvent? _deferredPrompt;
  bool _hiddenForSession = false;
  late PwaInstallState _state;

  @override
  PwaInstallState get state => _state;

  @override
  Stream<PwaInstallState> get changes => _controller.stream;

  @override
  Future<PwaInstallResult> install() async {
    if (_isInstalled()) {
      _hideForSession();
      return PwaInstallResult.unavailable;
    }

    if (_isIosSafari()) {
      _hideForSession();
      return PwaInstallResult.unavailable;
    }

    final prompt = _deferredPrompt;
    if (prompt == null) {
      _refresh();
      return PwaInstallResult.unavailable;
    }

    await prompt.prompt().toDart;
    final choice = await prompt.userChoice.toDart;
    final outcome = choice.outcome;

    _deferredPrompt = null;
    _hideForSession();
    return outcome == 'accepted'
        ? PwaInstallResult.accepted
        : PwaInstallResult.dismissed;
  }

  @override
  Future<void> dismiss() async {
    final dismissedUntil = DateTime.now().add(const Duration(days: 7));
    web.window.localStorage.setItem(
      _dismissedUntilKey,
      dismissedUntil.millisecondsSinceEpoch.toString(),
    );
    _hideForSession();
  }

  void _onBeforeInstallPrompt(web.Event event) {
    event.preventDefault();
    _deferredPrompt = _BeforeInstallPromptEvent(event as JSObject);
    _refresh();
  }

  void _onAppInstalled(web.Event event) {
    _deferredPrompt = null;
    _hideForSession();
  }

  void _hideForSession() {
    _hiddenForSession = true;
    _refresh();
  }

  void _refresh() {
    _state = _computeState();
    _controller.add(_state);
  }

  PwaInstallState _computeState() {
    final installed = _isInstalled();
    if (installed || _hiddenForSession || _isDismissed()) {
      return PwaInstallState(shouldShow: false, isInstalled: installed);
    }

    if (_isIosSafari()) {
      return const PwaInstallState(
        shouldShow: true,
        isInstalled: false,
        mode: PwaInstallMode.iosInstructions,
      );
    }

    if (_deferredPrompt != null) {
      return const PwaInstallState(
        shouldShow: true,
        isInstalled: false,
        mode: PwaInstallMode.nativePrompt,
      );
    }

    return PwaInstallState(shouldShow: false, isInstalled: installed);
  }

  bool _isInstalled() {
    final standaloneMedia = web.window.matchMedia('(display-mode: standalone)');
    final iosStandalone = _navigatorStandalone?.toDart == true;
    return standaloneMedia.matches || iosStandalone;
  }

  bool _isDismissed() {
    final raw = web.window.localStorage.getItem(_dismissedUntilKey);
    final timestamp = int.tryParse(raw ?? '');
    if (timestamp == null) {
      return false;
    }
    return DateTime.now().millisecondsSinceEpoch < timestamp;
  }

  bool _isIosSafari() {
    final userAgent = web.window.navigator.userAgent;
    final isIos = RegExp(r'iPad|iPhone|iPod').hasMatch(userAgent);
    final isSafari =
        userAgent.contains('Safari') &&
        !userAgent.contains('CriOS') &&
        !userAgent.contains('FxiOS') &&
        !userAgent.contains('EdgiOS');
    return isIos && isSafari;
  }
}
