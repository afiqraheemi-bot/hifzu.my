import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/native_sample_rate_stub.dart'
    if (dart.library.js_interop) 'package:hifzu_mobile/features/ai_recitation/application/native_sample_rate_web.dart';
import 'package:record/record.dart';

class RecordedRecitationAudio {
  const RecordedRecitationAudio({
    required this.bytes,
    required this.filename,
    required this.contentType,
    this.sampleRate,
    this.channels,
    this.encoding,
    this.duration,
  });

  final Uint8List bytes;
  final String filename;
  final String contentType;
  final int? sampleRate;
  final int? channels;
  final String? encoding;
  final Duration? duration;
}

abstract interface class RecitationAudioRecorder {
  Future<void> start();
  Future<RecordedRecitationAudio?> stop();
  Future<void> cancel();
}

class RecordPackageRecitationAudioRecorder implements RecitationAudioRecorder {
  RecordPackageRecitationAudioRecorder({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  static const _flushDelay = Duration(milliseconds: 700);

  final AudioRecorder _recorder;
  final List<int> _bytes = [];
  StreamSubscription<Uint8List>? _subscription;
  Completer<void>? _done;
  DateTime? _startedAt;

  // Resolved once per recording session (from web AudioContext or default 16 kHz).
  int _capturedSampleRate = 16000;

  @override
  Future<void> start() async {
    final permitted = await _recorder.hasPermission();
    if (!permitted) {
      throw StateError('Microphone permission denied.');
    }

    // On web, the browser AudioContext runs at its native rate (usually 48 kHz
    // or 44.1 kHz). Requesting 16 kHz may produce broken resampling where the
    // PCM bytes are at the native rate but the WAV header claims 16 kHz, causing
    // Deepgram to interpret Arabic speech as 3× fast-forward → empty transcript.
    // Solution: capture at the actual native rate so WAV header is truthful.
    final sampleRate = getNativeSampleRate();
    _capturedSampleRate = sampleRate;

    _bytes.clear();
    _done = Completer<void>();
    _startedAt = DateTime.now();

    final stream = await _recorder.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        autoGain: true,
        echoCancel: false,
        noiseSuppress: false,
      ),
    );

    _subscription = stream.listen(
      _bytes.addAll,
      onDone: () {
        if (!(_done?.isCompleted ?? true)) {
          _done?.complete();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!(_done?.isCompleted ?? true)) {
          _done?.completeError(error, stackTrace);
        }
      },
      cancelOnError: true,
    );
  }

  @override
  Future<RecordedRecitationAudio?> stop() async {
    await Future<void>.delayed(_flushDelay);
    await _recorder.stop();
    await _done?.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    await _subscription?.cancel();
    _subscription = null;

    if (_bytes.isEmpty) return null;

    final startedAt = _startedAt;
    final sampleRate = _capturedSampleRate;
    return RecordedRecitationAudio(
      bytes: _wavFromPcm16(
        Uint8List.fromList(_bytes),
        sampleRate: sampleRate,
        channels: 1,
      ),
      filename: 'hifzu-recitation.wav',
      contentType: 'audio/wav',
      sampleRate: sampleRate,
      channels: 1,
      encoding: 'linear16',
      duration: startedAt == null ? null : DateTime.now().difference(startedAt),
    );
  }

  @override
  Future<void> cancel() async {
    await _subscription?.cancel();
    _subscription = null;
    await _recorder.cancel();
  }

  Uint8List _wavFromPcm16(
    Uint8List pcm, {
    required int sampleRate,
    required int channels,
  }) {
    final byteRate = sampleRate * channels * 2;
    final blockAlign = channels * 2;
    final dataLength = pcm.length;
    final fileLength = 36 + dataLength;
    final header = ByteData(44);

    void writeAscii(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        header.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    header.setUint32(4, fileLength, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, channels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    header.setUint32(40, dataLength, Endian.little);

    final wav = Uint8List(44 + dataLength);
    wav.setAll(0, header.buffer.asUint8List());
    wav.setAll(44, pcm);

    return wav;
  }
}

final recitationAudioRecorderProvider = Provider<RecitationAudioRecorder>((
  ref,
) {
  final recorder = RecordPackageRecitationAudioRecorder();
  ref.onDispose(() => recorder.cancel());
  return recorder;
});
