import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract interface class ArabicSpeechRecognizer {
  RecitationSpeechMetadata? get lastMetadata;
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
  RecitationSpeechMetadata? _latestMetadata;
  Stopwatch? _sessionTimer;

  @override
  RecitationSpeechMetadata? get lastMetadata => _latestMetadata;

  @override
  Future<String> listen() async {
    if (_active != null && !_active!.isCompleted) {
      return _active!.future;
    }

    _latestWords = '';
    _latestMetadata = null;
    _sessionTimer = Stopwatch()..start();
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
        _latestMetadata = _metadataFromResult(result);
        if (kDebugMode) {
          debugPrint(
            'SemakBacaan STT result: '
            'raw_transcript="${result.recognizedWords}", '
            'confidence=${result.confidence}, '
            'final=${result.finalResult}, '
            'alternatives=${result.alternates.map((a) => {'transcript': a.recognizedWords, 'confidence': a.confidence}).toList()}, '
            'timestamps=unavailable, '
            'phonemes=unavailable, '
            'forced_alignment=unavailable, '
            'raw_audio_duration=unavailable',
          );
        }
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
      _sessionTimer?.stop();
      _active = null;
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();

  RecitationSpeechMetadata _metadataFromResult(SpeechRecognitionResult result) {
    final elapsed = _sessionTimer?.elapsed;
    final alternatives = result.alternates
        .map(
          (alternate) => RecitationTranscriptAlternative(
            transcript: alternate.recognizedWords,
            confidence: alternate.hasConfidenceRating
                ? alternate.confidence
                : null,
          ),
        )
        .where((alternative) => alternative.transcript.trim().isNotEmpty)
        .toList();

    return RecitationSpeechMetadata(
      transcriptConfidence: result.hasConfidenceRating
          ? result.confidence
          : null,
      alternatives: alternatives,
      duration: elapsed,
    );
  }
}

final arabicSpeechRecognizerProvider =
    Provider.autoDispose<ArabicSpeechRecognizer>((ref) {
      final recognizer = SpeechToTextArabicSpeechRecognizer();
      ref.onDispose(recognizer.cancel);
      return recognizer;
    });
