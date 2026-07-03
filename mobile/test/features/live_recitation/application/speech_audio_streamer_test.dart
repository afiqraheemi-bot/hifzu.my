import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:record/record.dart';

void main() {
  group('SpeechAudioStreamer', () {
    test('starts record stream with PCM16 16kHz mono config', () async {
      final recorder = _FakeLiveAudioRecorder();
      final streamer = SpeechAudioStreamer(recorder);

      final stream = await streamer.start();
      recorder.emit(Uint8List.fromList([1, 2, 3, 4]));

      expect(await stream.first, [1, 2, 3, 4]);
      expect(recorder.lastConfig?.encoder, AudioEncoder.pcm16bits);
      expect(recorder.lastConfig?.sampleRate, 16000);
      expect(recorder.lastConfig?.numChannels, 1);
      expect(streamer.isRecording, isTrue);

      await streamer.stop();
    });

    test('throws LiveRecitationStartException when microphone permission is unavailable', () async {
      final recorder = _FakeLiveAudioRecorder(hasPermissionResult: false);
      final streamer = SpeechAudioStreamer(recorder);

      expect(
        streamer.start(),
        throwsA(isA<LiveRecitationStartException>()),
      );
      expect(recorder.startStreamCalls, 0);
    });

    test('throws on double start in production-safe code path', () async {
      final recorder = _FakeLiveAudioRecorder();
      final streamer = SpeechAudioStreamer(recorder);

      await streamer.start();

      expect(streamer.start(), throwsStateError);

      await streamer.stop();
    });

    test('stop closes stream and stops recorder', () async {
      final recorder = _FakeLiveAudioRecorder();
      final streamer = SpeechAudioStreamer(recorder);

      final stream = await streamer.start();
      final done = expectLater(stream, emitsDone);

      await streamer.stop();

      expect(recorder.stopCalls, 1);
      expect(streamer.isRecording, isFalse);
      await done;
    });

    test('dispose stops recorder and releases adapter', () async {
      final recorder = _FakeLiveAudioRecorder();
      final streamer = SpeechAudioStreamer(recorder);

      await streamer.start();
      await streamer.dispose();

      expect(recorder.stopCalls, 1);
      expect(recorder.disposeCalls, 1);
    });
  });
}

class _FakeLiveAudioRecorder implements LiveAudioRecorder {
  _FakeLiveAudioRecorder({this.hasPermissionResult = true});

  final bool hasPermissionResult;
  final _controller = StreamController<Uint8List>.broadcast();

  RecordConfig? lastConfig;
  int startStreamCalls = 0;
  int stopCalls = 0;
  int disposeCalls = 0;

  void emit(Uint8List chunk) => _controller.add(chunk);

  @override
  Future<bool> hasPermission() async => hasPermissionResult;

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    startStreamCalls++;
    lastConfig = config;
    return _controller.stream;
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    await _controller.close();
    return null;
  }

  @override
  void dispose() {
    disposeCalls++;
  }
}
