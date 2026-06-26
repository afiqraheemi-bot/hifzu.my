import 'package:web/web.dart' as web;

int? _cached;

int getNativeSampleRate() => _cached ??= _detect();

int _detect() {
  try {
    final ctx = web.AudioContext();
    final rate = ctx.sampleRate.round();
    return rate > 8000 ? rate : 16000;
  } catch (_) {
    return 16000;
  }
}
