import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract interface class ArabicSpeechRecognizer {
  Future<String> listen();
  Future<void> stop();
  Future<void> cancel();
}

class SpeechToTextArabicSpeechRecognizer implements ArabicSpeechRecognizer {
  SpeechToTextArabicSpeechRecognizer({SpeechToText? speech})
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  Completer<String>? _active;
  String _latestWords = '';

  @override
  Future<String> listen() async {
    if (_active != null && !_active!.isCompleted) {
      return _active!.future;
    }

    _latestWords = '';
    final completer = Completer<String>();
    _active = completer;

    final available = await _speech.initialize(
      onError: (SpeechRecognitionError error) {
        if (!completer.isCompleted) {
          completer.completeError(
            StateError(
              error.errorMsg.isEmpty ? 'Rakaman gagal.' : error.errorMsg,
            ),
          );
        }
      },
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') &&
            _latestWords.trim().isNotEmpty &&
            !completer.isCompleted) {
          completer.complete(_latestWords.trim());
        }
      },
    );

    if (!available) {
      _active = null;
      throw StateError('Mikrofon atau pengecaman suara tidak tersedia.');
    }

    await _speech.listen(
      onResult: (result) {
        _latestWords = result.recognizedWords;
        if (result.finalResult && !completer.isCompleted) {
          completer.complete(_latestWords.trim());
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: 'ar_SA',
        partialResults: true,
        listenMode: ListenMode.dictation,
        listenFor: const Duration(seconds: 25),
        pauseFor: const Duration(seconds: 4),
      ),
    );

    try {
      final transcript = await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () async {
          await _speech.stop();
          if (_latestWords.trim().isEmpty) {
            throw TimeoutException('Tiada bacaan dikesan.');
          }
          return _latestWords.trim();
        },
      );
      if (transcript.trim().isEmpty) {
        throw StateError('Tiada bacaan dikesan.');
      }
      return transcript.trim();
    } finally {
      _active = null;
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}

final arabicSpeechRecognizerProvider =
    Provider.autoDispose<ArabicSpeechRecognizer>((ref) {
      final recognizer = SpeechToTextArabicSpeechRecognizer();
      ref.onDispose(recognizer.cancel);
      return recognizer;
    });
