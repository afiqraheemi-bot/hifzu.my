import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/live_recitation/application/native_sample_rate_stub.dart'
    if (dart.library.js_interop) 'package:hifzu_mobile/features/live_recitation/application/native_sample_rate_web.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:record/record.dart';

abstract interface class LiveAudioRecorder {
  Future<bool> hasPermission();

  Future<Stream<Uint8List>> startStream(RecordConfig config);

  Future<String?> stop();

  void dispose();
}

class RecordPackageLiveAudioRecorder implements LiveAudioRecorder {
  RecordPackageLiveAudioRecorder([AudioRecorder? recorder])
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) {
    return _recorder.startStream(config);
  }

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  void dispose() => _recorder.dispose();
}

/// Captures PCM 16kHz mono audio from the microphone and exposes it as a
/// [Stream<Uint8List>] of raw audio chunks.
///
/// Responsibilities:
///  - Open the audio session with the correct format.
///  - Emit audio chunks continuously while listening.
///  - Stop cleanly on [stop] or disposal.
///
/// NOT responsible for WebSocket transport or STT logic.
class SpeechAudioStreamer {
  SpeechAudioStreamer(this._recorder);

  final LiveAudioRecorder _recorder;
  StreamSubscription<Uint8List>? _subscription;
  StreamController<Uint8List>? _controller;

  static const channels = 1;
  static const bitRate = 256000;
  static const encoder = AudioEncoder.pcm16bits;

  static int preferredSampleRate() => getNativeSampleRate();

  bool get isRecording => _controller != null && !(_controller!.isClosed);

  /// Start capturing audio.
  ///
  /// Returns a broadcast stream of raw PCM chunks. The caller is responsible
  /// for consuming the stream — unconsumed chunks are discarded.
  Future<Stream<Uint8List>> start() async {
    if (isRecording) {
      throw StateError('SpeechAudioStreamer is already recording.');
    }

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      throw const LiveRecitationStartException(
        'Izin mikrofon diperlukan untuk bacaan langsung. '
        'Sila benarkan akses mikrofon dalam tetapan peranti.',
      );
    }

    _controller = StreamController<Uint8List>.broadcast();

    final rawStream = await _recorder.startStream(
      RecordConfig(
        encoder: encoder,
        sampleRate: preferredSampleRate(),
        numChannels: channels,
        bitRate: bitRate,
        autoGain: true,
        echoCancel: false,
        noiseSuppress: false,
      ),
    );

    _subscription = rawStream.listen(
      (chunk) {
        if (!(_controller?.isClosed ?? true)) {
          _controller?.add(chunk);
        }
      },
      onError: (Object error, StackTrace stack) {
        _controller?.addError(error, stack);
      },
      onDone: () => _controller?.close(),
      cancelOnError: false,
    );

    return _controller!.stream;
  }

  /// Stop capturing and close the stream.
  Future<void> stop() async {
    if (!isRecording && _subscription == null) {
      return;
    }

    final subscription = _subscription;
    final controller = _controller;
    _subscription = null;
    _controller = null;

    await _recorder.stop();
    unawaited(subscription?.cancel() ?? Future<void>.value());
    unawaited(controller?.close() ?? Future<void>.value());
  }

  Future<void> dispose() async {
    await stop();
    _recorder.dispose();
  }
}

final speechAudioStreamerProvider = Provider<SpeechAudioStreamer>((ref) {
  final streamer = SpeechAudioStreamer(RecordPackageLiveAudioRecorder());
  ref.onDispose(streamer.dispose);
  return streamer;
});
