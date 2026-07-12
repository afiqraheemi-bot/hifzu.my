import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_controller.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_haptics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:record/record.dart';

void main() {
  group('LiveRecitationController integration', () {
    test('correct word advances pointer', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.socket.emitWordData([
        {'word': 'قل', 'start': 1.0, 'end': 1.25, 'confidence': 0.93},
      ], isFinal: true);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 1);
      expect(session.matchResults[0].type, WordMatchType.match);
      expect(harness.haptics.mismatchCount, 0);
    });

    test(
      'next ayah start waits for completed cleanup and opens fresh runtime',
      () async {
        final stopCompleter = Completer<String?>();
        final harness = _Harness(stopCompleter: stopCompleter);
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        expect(
          harness.container.read(liveRecitationControllerProvider).status,
          LiveRecitationStatus.completed,
        );
        expect(harness.socketConnector.connectCount, 1);
        expect(harness.recorder.startStreamCalls, 1);

        final oldSocket = harness.socket;
        final nextSocket = harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        await _flush();

        expect(
          harness.container.read(liveRecitationControllerProvider).status,
          LiveRecitationStatus.connecting,
          reason: 'new session must wait for old mic cleanup',
        );
        expect(harness.socketConnector.connectCount, 1);
        expect(harness.recorder.startStreamCalls, 1);

        stopCompleter.complete(null);
        await nextStart;
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0);
        expect(session.matchResults, hasLength(2));
        expect(harness.socketConnector.connectCount, 2);
        expect(harness.recorder.startStreamCalls, 2);
        expect(oldSocket.closed, isTrue);
        expect(nextSocket.closed, isFalse);
      },
    );

    test('cleanup timeout continues into a fresh listening session', () async {
      final harness = _Harness(stopCompleter: Completer<String?>());
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.emitFinalWords(['قل', 'هو']);
      await _flush();

      harness.useFreshSocket();
      final nextStart = harness.start(
        'ٱللَّهُ أَحَدٌ',
        mode: LiveRecitationMode.mutalaah,
      );

      await Future<void>.delayed(const Duration(milliseconds: 850));
      await nextStart;

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 0);
      expect(harness.socketConnector.connectCount, 2);
      expect(harness.recorder.startStreamCalls, 2);
    });

    test('prepare throws and transitions into error state', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.socket.throwOnClose = true;
      harness.useFreshSocket();

      await harness.start('ٱللَّهُ أَحَدٌ', mode: LiveRecitationMode.mutalaah);

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.error);
      expect(session.errorMessage, contains('Tidak dapat memulakan sesi'));
      expect(session.isConnecting, isFalse);
      expect(harness.socketConnector.connectCount, 1);
    });

    test('setup exception never leaves controller connecting', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.socket.throwOnClose = true;
      harness.useFreshSocket();

      await harness.start('ٱللَّهُ أَحَدٌ', mode: LiveRecitationMode.mutalaah);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.error);
      expect(session.status, isNot(LiveRecitationStatus.connecting));
    });

    test(
      'old cleanup callbacks are ignored after completed cleanup timeout',
      () async {
        final stopCompleter = Completer<String?>();
        final harness = _Harness(stopCompleter: stopCompleter);
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        final oldSocket = harness.socket;
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        final nextSocket = harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        await Future<void>.delayed(const Duration(milliseconds: 850));
        await nextStart;

        oldSocket.emitWords(['قل', 'هو'], isFinal: true);
        await _flush();

        var session = harness.container.read(liveRecitationControllerProvider);
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0);
        expect(session.matchResults.every((result) => result.isPending), true);

        stopCompleter.complete(null);
        await _flush();
        nextSocket.emitWords(['الله', 'احد'], isFinal: true);
        await _flush();

        session = harness.container.read(liveRecitationControllerProvider);
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 2);
      },
    );

    test(
      'late cleanup completion after timeout does not mutate new state',
      () async {
        final stopCompleter = Completer<String?>();
        final harness = _Harness(stopCompleter: stopCompleter);
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        await Future<void>.delayed(const Duration(milliseconds: 850));
        await nextStart;

        expect(
          harness.container.read(liveRecitationControllerProvider).status,
          LiveRecitationStatus.listening,
        );

        stopCompleter.complete(null);
        await _flush();
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0);
        expect(
          session.matchResults.every((result) => result.isPending),
          isTrue,
        );
        expect(harness.recorder.activeStreams, 1);
        expect(harness.socketConnector.connectCount, 2);
      },
    );

    test('stale cleanup generation guard logs ignored mutation', () async {
      final stopCompleter = Completer<String?>();
      final harness = _Harness(stopCompleter: stopCompleter);
      addTearDown(harness.dispose);

      final logs = await _captureDebugLogs(() async {
        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        await Future<void>.delayed(const Duration(milliseconds: 850));
        await nextStart;
        stopCompleter.complete(null);
        await _flush();
        await _flush();
      });

      expect(
        logs,
        contains(
          contains(
            'LiveRecitation lifecycle: stale cleanup state mutation ignored',
          ),
        ),
      );
      expect(
        logs,
        contains(
          contains(
            'LiveRecitation lifecycle: old cleanup completed after timeout',
          ),
        ),
      );
      expect(
        harness.container.read(liveRecitationControllerProvider).status,
        LiveRecitationStatus.listening,
      );
    });

    test(
      'exactly one active session after repeated next-ayah transitions',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        for (final target in [
          'ٱللَّهُ أَحَدٌ',
          'ٱللَّهُ ٱلصَّمَدُ',
          'لَمْ يَلِدْ',
          'وَلَمْ يُولَدْ',
        ]) {
          final socket = harness.useFreshSocket();
          await harness.start(target, mode: LiveRecitationMode.mutalaah);
          expect(harness.recorder.activeStreams, 1);
          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.listening,
          );
          socket.emitWords(
            QuranArabicNormalizer.tokenize(target),
            isFinal: true,
          );
          await _flush();
          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.completed,
          );
        }

        expect(harness.socketConnector.connectCount, 5);
        expect(harness.recorder.startStreamCalls, 5);
        expect(harness.recorder.activeStreams, 0);
      },
    );

    test(
      'cleanup timeout does not suppress a later legitimate error',
      () async {
        final harness = _Harness(
          stopCompleter: Completer<String?>(),
          failOnCreateSessionCall: 2,
        );
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        await Future<void>.delayed(const Duration(milliseconds: 850));
        await nextStart;

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.error);
        expect(session.errorMessage, contains('Tidak dapat memulakan sesi'));
        expect(harness.socketConnector.connectCount, 1);
        expect(session.isConnecting, isFalse);
      },
    );

    test('retry after cleanup timeout opens a fresh session', () async {
      final harness = _Harness(stopCompleter: Completer<String?>());
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.emitFinalWords(['قل', 'هو']);
      await _flush();

      harness.useFreshSocket();
      final retry = harness.container
          .read(liveRecitationControllerProvider.notifier)
          .restart('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      await Future<void>.delayed(const Duration(milliseconds: 850));
      await retry;

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 0);
      expect(harness.socketConnector.connectCount, 2);
      expect(harness.recorder.startStreamCalls, 2);
    });

    test('no infinite connecting state after stalled cleanup', () async {
      final harness = _Harness(stopCompleter: Completer<String?>());
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.emitFinalWords(['قل', 'هو']);
      await _flush();

      harness.useFreshSocket();
      final nextStart = harness.start(
        'ٱللَّهُ أَحَدٌ',
        mode: LiveRecitationMode.mutalaah,
      );
      await Future<void>.delayed(const Duration(milliseconds: 850));
      await nextStart;

      expect(
        harness.container.read(liveRecitationControllerProvider).status,
        isNot(LiveRecitationStatus.connecting),
      );
    });

    test(
      'old connection callbacks are ignored after next ayah transition',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        final oldSocket = harness.socket;
        final nextSocket = harness.useFreshSocket();
        final nextStart = harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );

        oldSocket.emitWords(['قل'], isFinal: true);
        await nextStart;
        await _flush();

        var session = harness.container.read(liveRecitationControllerProvider);
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0);
        expect(session.matchResults.every((r) => r.isPending), isTrue);

        nextSocket.emitWords(['الله', 'احد'], isFinal: true);
        await _flush();

        session = harness.container.read(liveRecitationControllerProvider);
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 2);
      },
    );

    test(
      'multiple consecutive next ayah transitions use one mic and socket each',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        var nextSocket = harness.useFreshSocket();
        await harness.start(
          'ٱللَّهُ أَحَدٌ',
          mode: LiveRecitationMode.mutalaah,
        );
        nextSocket.emitWords(['الله', 'احد'], isFinal: true);
        await _flush();

        nextSocket = harness.useFreshSocket();
        await harness.start(
          'ٱللَّهُ ٱلصَّمَدُ',
          mode: LiveRecitationMode.mutalaah,
        );
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0);
        expect(session.transcript.fullText, isEmpty);
        expect(harness.socketConnector.connectCount, 3);
        expect(harness.recorder.startStreamCalls, 3);
        expect(harness.recorder.activeStreams, 1);

        nextSocket.emitWords(['الله', 'الصمد'], isFinal: true);
        await _flush();
        expect(
          harness.container.read(liveRecitationControllerProvider).status,
          LiveRecitationStatus.completed,
        );
      },
    );

    test('retry after next ayah transition opens a fresh session', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ', mode: LiveRecitationMode.mutalaah);
      harness.emitFinalWords(['قل', 'هو']);
      await _flush();

      final nextSocket = harness.useFreshSocket();
      await harness.start('ٱللَّهُ أَحَدٌ', mode: LiveRecitationMode.mutalaah);
      nextSocket.emitWords(['الله', 'احد'], isFinal: true);
      await _flush();

      harness.useFreshSocket();
      await harness.container
          .read(liveRecitationControllerProvider.notifier)
          .restart('ٱللَّهُ أَحَدٌ', mode: LiveRecitationMode.mutalaah);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 0);
      expect(harness.socketConnector.connectCount, 3);
      expect(harness.recorder.activeStreams, 1);
    });

    test('interim words advance pointer before finalization', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.emitInterimWords(['قل']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 1);
      expect(session.matchResults[0].type, WordMatchType.match);
      expect(session.transcript.interimText, 'قل');
    });

    test('final repeat of processed interim word is ignored', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.emitInterimWords(['قل']);
      await _flush();
      harness.emitFinalWords(['قل']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.wordPointer, 1);
      expect(session.matchResults[0].type, WordMatchType.match);
      expect(session.matchResults[1].type, WordMatchType.pending);
    });

    test('wrong word triggers mistake state and haptic', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.emitFinalWords(['رب']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.wordPointer, 0);
      expect(session.matchResults[0].type, WordMatchType.mismatch);
      expect(session.matchResults[0].receivedWord, 'رب');
      expect(harness.haptics.mismatchCount, 1);
    });

    test(
      'mutalaah accepts medium-confidence consonant-only vowel match',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('عَلِمَ', mode: LiveRecitationMode.mutalaah);
        harness.socket.emitWordData([
          {'word': 'علم', 'start': 0.0, 'end': 0.25, 'confidence': 0.74},
        ], isFinal: true);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.wordPointer, 1);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(harness.haptics.mismatchCount, 0);
      },
    );

    test('hafazan receives words, reveals progress, and completes', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start(
        'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
        mode: LiveRecitationMode.hafazan,
      );
      harness.emitFinalWords(['قل', 'يا', 'ايها', 'الكافرون']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.completed);
      expect(session.wordPointer, 3);
      expect(session.matchResults.map((r) => r.type), [
        WordMatchType.match,
        WordMatchType.match,
        WordMatchType.match,
      ]);
    });

    test(
      'hafazan and murajaah use the same controller lifecycle path',
      () async {
        for (final mode in [
          LiveRecitationMode.hafazan,
          LiveRecitationMode.murajaah,
        ]) {
          final harness = _Harness();
          addTearDown(harness.dispose);

          await harness.start('قُلْ هُوَ ٱللَّهُ أَحَدٌ', mode: mode);
          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.listening,
            reason: mode.name,
          );
          expect(harness.socketConnector.connectCount, 1, reason: mode.name);
          expect(harness.recorder.startStreamCalls, 1, reason: mode.name);

          harness.emitFinalWords(['قل', 'هو', 'الله', 'احد']);
          await _flush();

          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.completed,
            reason: mode.name,
          );
          expect(harness.recorder.activeStreams, 0, reason: mode.name);
        }
      },
    );

    test('hafazan long ayah does not hang', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      final ayah = _quranAyah(2, 282);
      final words = QuranArabicNormalizer.tokenize(
        ayah,
        surahNumber: 2,
        ayahNumber: 282,
      );

      await harness.start(
        ayah,
        mode: LiveRecitationMode.hafazan,
        surahNumber: 2,
        ayahNumber: 282,
      );
      harness.emitFinalWords(words);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.completed);
      expect(session.wordPointer, words.length);
      expect(session.matchResults, hasLength(words.length));
    });

    test(
      'murajaah stays strict on medium-confidence consonant-only vowel match',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('عَلِمَ', mode: LiveRecitationMode.murajaah);
        harness.socket.emitWordData([
          {'word': 'علم', 'start': 0.0, 'end': 0.25, 'confidence': 0.74},
        ], isFinal: true);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.wordPointer, 0);
        expect(session.matchResults[0].type, WordMatchType.mismatch);
        expect(harness.haptics.mismatchCount, 1);
      },
    );

    test(
      'skipped word recovery marks skipped word and keeps later word matched',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ ٱللَّهُ');
        harness.emitFinalWords(['قل', 'الله']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.wordPointer, 3);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.skip);
        expect(session.matchResults[2].type, WordMatchType.match);
        expect(harness.haptics.mismatchCount, 0);
      },
    );

    test(
      'repeated phrase rewinds progress and rechecks following words',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ ٱللَّهُ أَحَدٌ');
        harness.emitFinalWords(['قل', 'هو']);
        await _flush();

        var session = harness.container.read(liveRecitationControllerProvider);
        expect(session.wordPointer, 2);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.match);
        expect(session.matchResults[2].type, WordMatchType.pending);

        harness.socket.emitWordData([
          {'word': 'قل', 'start': 1.0, 'end': 1.25, 'confidence': 0.93},
        ], isFinal: true);
        await _flush();

        session = harness.container.read(liveRecitationControllerProvider);
        expect(session.wordPointer, 1);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.pending);
        expect(session.matchResults[2].type, WordMatchType.pending);

        harness.socket.emitWordData([
          {'word': 'هو', 'start': 1.4, 'end': 1.65, 'confidence': 0.93},
          {'word': 'الله', 'start': 1.8, 'end': 2.05, 'confidence': 0.93},
          {'word': 'احد', 'start': 2.2, 'end': 2.45, 'confidence': 0.93},
        ], isFinal: true);
        await _flush();

        session = harness.container.read(liveRecitationControllerProvider);
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 4);
        expect(
          session.matchResults.map((result) => result.type),
          everyElement(WordMatchType.match),
        );
        expect(harness.haptics.mismatchCount, 0);
      },
    );

    test('haptic fires only on mismatch', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ ٱللَّهُ');
      harness.emitFinalWords(['قل', 'الله', 'رب']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.matchResults[0].type, WordMatchType.match);
      expect(session.matchResults[1].type, WordMatchType.skip);
      expect(session.matchResults[2].type, WordMatchType.match);
      expect(harness.haptics.mismatchCount, 0);
    });

    test('done state is reached when target ayah completes', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.emitFinalWords(['قل', 'هو']);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.completed);
      expect(session.wordPointer, 2);
      expect(harness.socket.closeStreamSent, isTrue);
      expect(harness.socket.cancelCount, greaterThanOrEqualTo(1));
    });

    test('audio chunks are forwarded to the streaming socket', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ');
      harness.recorder.emit(Uint8List.fromList([1, 2, 3]));
      await _flush();

      expect(harness.socket.audioChunks, hasLength(1));
      expect(harness.socket.audioChunks.single, [1, 2, 3]);
    });

    test('expired credential aborts before websocket connection', () async {
      final harness = _Harness(credentialExpired: true);
      addTearDown(harness.dispose);

      await harness.start('قُلْ');
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.error);
      expect(session.errorMessage, contains('credential has expired'));
      expect(harness.socketConnector.connectCount, 0);
      expect(harness.recorder.started, isFalse);
    });

    test('same timestamp words are not dropped', () async {
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ');
      harness.socket.emitWordData([
        {'word': 'قل', 'start': 0.0, 'end': 0.25, 'confidence': 0.93},
        {'word': 'هو', 'start': 0.0, 'end': 0.25, 'confidence': 0.93},
      ], isFinal: true);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.completed);
      expect(session.wordPointer, 2);
      expect(
        session.matchResults.map((result) => result.type),
        everyElement(WordMatchType.match),
      );
    });

    test(
      'reconnect resets timestamp deduplication and preserves pointer',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ');
        harness.socket.emitWordData([
          {'word': 'قل', 'start': 0.0, 'end': 0.25, 'confidence': 0.93},
        ], isFinal: true);
        await _flush();

        final nextSocket = harness.useFreshSocket();
        harness.socket.emitError(Exception('network lost'));
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        await _flush();

        nextSocket.emitWordData([
          {'word': 'هو', 'start': 0.0, 'end': 0.25, 'confidence': 0.93},
        ], isFinal: true);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 2);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.match);
      },
    );

    test('reconnect clears mismatch streak so pre-drop mismatches do not '
        'trigger auto-advance on first word after reconnect', () async {
      // maxConsecutiveMismatches default = 3; emit 2 mismatches before drop.
      // Without resetTransientState(), the first wrong word after reconnect
      // would make streak = 3 and incorrectly auto-advance the pointer.
      final harness = _Harness();
      addTearDown(harness.dispose);

      await harness.start('قُلْ هُوَ ٱللَّهُ');

      harness.emitFinalWords(['قل']); // pointer → 1
      await _flush();
      harness.emitFinalWords(['رب']); // mismatch 1 (streak = 1)
      await _flush();
      harness.emitFinalWords(['رب']); // mismatch 2 (streak = 2)
      await _flush();

      final nextSocket = harness.useFreshSocket();
      harness.socket.emitError(Exception('network lost'));
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await _flush();

      // After reconnect, streak must have been reset.
      // Emit one wrong word — streak should become 1 (not 3), so no auto-advance.
      nextSocket.emitWords(['رب'], isFinal: true);
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      // Pointer must still be at 1 (هو); if streak wasn't reset it'd be 2
      expect(session.wordPointer, 1);
      expect(session.matchResults[1].type, WordMatchType.mismatch);
      expect(session.matchResults[1].receivedWord, 'رب');
    });

    test(
      'words with null timestamps are deduped by key — not processed twice',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ');

        // Emit the same word twice with no start/end timestamps.
        // Both produce key '-1:-1:قل'; the second must be deduped.
        harness.socket.emitWordData([
          {'word': 'قل', 'confidence': 0.95},
        ], isFinal: true);
        await _flush();
        harness.socket.emitWordData([
          {'word': 'قل', 'confidence': 0.95},
        ], isFinal: true);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.wordPointer, 1); // processed exactly once
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.pending);
      },
    );

    test(
      'malformed Deepgram response with non-map alternative is silently ignored',
      () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ هُوَ');

        // alternatives[0] is a String, not a Map — must not crash.
        harness.socket.emit(
          jsonEncode({
            'is_final': true,
            'channel': {
              'alternatives': ['not-a-map'],
            },
          }),
        );
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.listening);
        expect(session.wordPointer, 0); // nothing was processed
      },
    );

    test(
      'backend 4xx permanent error surfaces immediately without reconnect attempts',
      () async {
        final harness = _Harness(permanentError: true);
        addTearDown(harness.dispose);

        await harness.start('قُلْ');
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.error);
        expect(session.errorMessage, contains('Tidak dapat memulakan sesi'));
        // No WebSocket connection was attempted
        expect(harness.socketConnector.connectCount, 0);
        expect(harness.recorder.started, isFalse);
      },
    );

    test('microphone permission error cleans up websocket', () async {
      final harness = _Harness(microphoneAllowed: false);
      addTearDown(harness.dispose);

      await harness.start('قُلْ');
      await _flush();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.error);
      expect(session.errorMessage, contains('Izin mikrofon diperlukan'));
      expect(harness.socket.closeStreamSent, isTrue);
      expect(harness.socket.closed, isTrue);
      expect(harness.recorder.started, isFalse);
    });

    group('final bug bash ayah cases', () {
      test('Al-Kafirun ayah 1 correct reading completes cleanly', () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ');
        harness.emitFinalWords(['قل', 'يا', 'ايها', 'الكافرون']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 3);
        expect(
          session.matchResults.map((result) => result.type),
          everyElement(WordMatchType.match),
        );
        expect(harness.haptics.mismatchCount, 0);
      });

      test('Al-Falaq ayah 1 correct reading completes cleanly', () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ');
        harness.emitFinalWords(['قل', 'اعوذ', 'برب', 'الفلق']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 4);
        expect(
          session.matchResults.map((result) => result.type),
          everyElement(WordMatchType.match),
        );
        expect(harness.haptics.mismatchCount, 0);
      });

      test('skipping a middle word marks only that word as skipped', () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ');
        harness.emitFinalWords(['قل', 'برب', 'الفلق']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.wordPointer, 4);
        expect(session.matchResults[0].type, WordMatchType.match);
        expect(session.matchResults[1].type, WordMatchType.skip);
        expect(session.matchResults[2].type, WordMatchType.match);
        expect(session.matchResults[3].type, WordMatchType.match);
        expect(harness.haptics.mismatchCount, 0);
      });

      test(
        'extra word triggers haptic but recovers on the next correct word',
        () async {
          final harness = _Harness();
          addTearDown(harness.dispose);

          await harness.start('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ');
          harness.emitFinalWords(['قل', 'رب', 'اعوذ']);
          await _flush();

          final session = harness.container.read(
            liveRecitationControllerProvider,
          );
          expect(session.status, LiveRecitationStatus.listening);
          expect(session.wordPointer, 2);
          expect(session.matchResults[0].type, WordMatchType.match);
          expect(session.matchResults[1].type, WordMatchType.match);
          expect(session.matchResults[2].type, WordMatchType.pending);
          expect(harness.haptics.mismatchCount, 1);
        },
      );

      test(
        'wrong last word stays rejected and does not complete ayah',
        () async {
          final harness = _Harness();
          addTearDown(harness.dispose);

          await harness.start('قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ');
          harness.emitFinalWords(['قل', 'يا', 'ايها', 'المؤمنون']);
          await _flush();

          final session = harness.container.read(
            liveRecitationControllerProvider,
          );
          expect(session.status, LiveRecitationStatus.listening);
          expect(session.wordPointer, 2);
          expect(session.matchResults[0].type, WordMatchType.match);
          expect(session.matchResults[1].type, WordMatchType.match);
          expect(session.matchResults[2].type, WordMatchType.mismatch);
          expect(session.matchResults[2].receivedWord, 'المؤمنون');
          expect(harness.haptics.mismatchCount, 1);
        },
      );

      test('Al-Kawthar ayah 1 correct reading completes cleanly', () async {
        // P0 regression: this ayah was getting stuck mid-session.
        // إِنَّا→انا, أَعْطَيْنَـٰكَ→اعطيناك (tatweel+dagger-alif), ٱلْكَوْثَرَ→الكوثر
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ');
        harness.emitFinalWords(['انا', 'اعطيناك', 'الكوثر']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 3);
        expect(
          session.matchResults.map((r) => r.type),
          everyElement(WordMatchType.match),
        );
        expect(harness.haptics.mismatchCount, 0);
      });

      test('Al-Kawthar ayah 1 accepts final waqf vowel artifact', () async {
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.start('إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ');
        harness.emitFinalWords(['انا', 'اعطيناك', 'كوثره']);
        await _flush();

        final session = harness.container.read(
          liveRecitationControllerProvider,
        );
        expect(session.status, LiveRecitationStatus.completed);
        expect(session.wordPointer, 3);
        expect(
          session.matchResults.map((r) => r.type),
          everyElement(WordMatchType.match),
        );
        expect(harness.haptics.mismatchCount, 0);
      });

      test(
        'Al-Kawthar ayah 1 — wrong last letter rejected, ayah not completed',
        () async {
          final harness = _Harness();
          addTearDown(harness.dispose);

          await harness.start('إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ');
          // الكوثز has ز in final position instead of ر
          harness.emitFinalWords(['انا', 'اعطيناك', 'الكوثز']);
          await _flush();

          final session = harness.container.read(
            liveRecitationControllerProvider,
          );
          expect(session.status, LiveRecitationStatus.listening);
          expect(session.wordPointer, 2);
          expect(session.matchResults[0].type, WordMatchType.match);
          expect(session.matchResults[1].type, WordMatchType.match);
          expect(session.matchResults[2].type, WordMatchType.mismatch);
          expect(harness.haptics.mismatchCount, 1);
        },
      );

      test(
        'Al-Kawthar ayah 1 — completes only on final word, not before',
        () async {
          final harness = _Harness();
          addTearDown(harness.dispose);

          await harness.start('إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ');

          harness.emitFinalWords(['انا', 'اعطيناك']);
          await _flush();
          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.listening,
          );

          // Use explicit later timestamps: endMs=1050 > _lastProcessedWordEndMs=650
          harness.socket.emitWordData([
            {'word': 'الكوثر', 'start': 0.8, 'end': 1.05, 'confidence': 0.93},
          ], isFinal: true);
          await _flush();
          expect(
            harness.container.read(liveRecitationControllerProvider).status,
            LiveRecitationStatus.completed,
          );
        },
      );
    });
  });
}

class _Harness {
  _Harness({
    bool credentialExpired = false,
    bool microphoneAllowed = true,
    bool permanentError = false,
    int? failOnCreateSessionCall,
    Completer<String?>? stopCompleter,
  }) : recorder = _FakeLiveAudioRecorder(
         permissionGranted: microphoneAllowed,
         stopCompleter: stopCompleter,
       ),
       socket = _FakeLiveSttSocketConnection(),
       socketConnector = _FakeLiveSttSocketConnector(
         _FakeLiveSttSocketConnection(),
       ),
       haptics = _FakeLiveRecitationHaptics() {
    socketConnector.connection = socket;
    container = ProviderContainer(
      overrides: [
        liveSttRemoteDataSourceProvider.overrideWithValue(
          _FakeLiveSttRemoteDataSource(
            credentialExpired: credentialExpired,
            throwPermanentError: permanentError,
            failOnCreateSessionCall: failOnCreateSessionCall,
          ),
        ),
        speechAudioStreamerProvider.overrideWithValue(
          SpeechAudioStreamer(recorder),
        ),
        liveSttSocketConnectorProvider.overrideWithValue(socketConnector),
        liveRecitationHapticsProvider.overrideWithValue(haptics),
      ],
    );
  }

  late final ProviderContainer container;
  final _FakeLiveAudioRecorder recorder;
  final _FakeLiveSttSocketConnection socket;
  final _FakeLiveSttSocketConnector socketConnector;
  final _FakeLiveRecitationHaptics haptics;

  Future<void> start(
    String targetText, {
    LiveRecitationMode mode = LiveRecitationMode.hafazan,
    int? surahNumber,
    int? ayahNumber,
  }) {
    return container
        .read(liveRecitationControllerProvider.notifier)
        .start(
          targetText,
          mode: mode,
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
        );
  }

  void emitFinalWords(List<String> words) =>
      socket.emitWords(words, isFinal: true);

  void emitInterimWords(List<String> words) =>
      socket.emitWords(words, isFinal: false);

  _FakeLiveSttSocketConnection useFreshSocket() {
    final next = _FakeLiveSttSocketConnection();
    socketConnector.connection = next;
    return next;
  }

  void dispose() => container.dispose();
}

class _FakeLiveSttRemoteDataSource implements LiveSttRemoteDataSource {
  _FakeLiveSttRemoteDataSource({
    this.credentialExpired = false,
    this.throwPermanentError = false,
    this.failOnCreateSessionCall,
  });

  final bool credentialExpired;
  final bool throwPermanentError;
  final int? failOnCreateSessionCall;
  int createSessionCalls = 0;

  @override
  Future<LiveSttCredential> createSession({
    required int sampleRate,
    int channels = 1,
    String encoding = 'linear16',
  }) async {
    createSessionCalls++;
    if (throwPermanentError || createSessionCalls == failOnCreateSessionCall) {
      throw const LiveRecitationStartException(
        'Tidak dapat memulakan sesi langsung. Sila cuba semula.',
      );
    }
    return LiveSttCredential(
      wsUrl: 'wss://example.test/live',
      token: 'temporary-token',
      authorizationType: 'bearer',
      expiresAt: credentialExpired
          ? DateTime.now().subtract(const Duration(seconds: 1))
          : DateTime.now().add(const Duration(minutes: 1)),
      provider: 'deepgram',
      config: {
        'encoding': encoding,
        'sample_rate': sampleRate,
        'channels': channels,
      },
    );
  }
}

class _FakeLiveSttSocketConnector implements LiveSttSocketConnector {
  _FakeLiveSttSocketConnector(this.connection);

  _FakeLiveSttSocketConnection connection;
  int connectCount = 0;

  @override
  LiveSttSocketConnection connect(LiveSttCredential credential) {
    connectCount++;
    return connection;
  }
}

class _FakeLiveSttSocketConnection implements LiveSttSocketConnection {
  _FakeLiveSttSocketConnection() {
    _controller = StreamController<dynamic>.broadcast(
      onCancel: () => cancelCount++,
    );
  }

  late final StreamController<dynamic> _controller;
  final audioChunks = <Uint8List>[];
  bool closeStreamSent = false;
  bool closed = false;
  bool throwOnClose = false;
  int cancelCount = 0;

  void emit(String message) => _controller.add(message);

  void emitError(Object error) => _controller.addError(error);

  void emitWords(List<String> words, {required bool isFinal}) => emit(
    jsonEncode({
      'is_final': isFinal,
      'channel': {
        'alternatives': [
          {
            'transcript': words.join(' '),
            'words': [
              for (var i = 0; i < words.length; i++)
                {
                  'word': words[i],
                  'start': i * 0.4,
                  'end': i * 0.4 + 0.25,
                  'confidence': 0.93,
                },
            ],
          },
        ],
      },
    }),
  );

  void emitWordData(
    List<Map<String, Object?>> words, {
    required bool isFinal,
  }) => emit(
    jsonEncode({
      'is_final': isFinal,
      'channel': {
        'alternatives': [
          {
            'transcript': words.map((word) => word['word']).join(' '),
            'words': words,
          },
        ],
      },
    }),
  );

  @override
  Stream<dynamic> get stream => _controller.stream;

  @override
  void sendAudio(Uint8List chunk) => audioChunks.add(chunk);

  @override
  void sendKeepAlive() {}

  @override
  void sendCloseStream() => closeStreamSent = true;

  @override
  Future<void> close() async {
    if (throwOnClose) {
      throw StateError('socket close failed');
    }
    closed = true;
    await _controller.close();
  }
}

class _FakeLiveRecitationHaptics implements LiveRecitationHaptics {
  int mismatchCount = 0;

  @override
  Future<void> notifyMismatch() async => mismatchCount++;
}

class _FakeLiveAudioRecorder implements LiveAudioRecorder {
  _FakeLiveAudioRecorder({required this.permissionGranted, this.stopCompleter});

  final _controller = StreamController<Uint8List>.broadcast();
  final bool permissionGranted;
  final Completer<String?>? stopCompleter;
  bool started = false;
  int startStreamCalls = 0;
  int stopCalls = 0;
  int activeStreams = 0;

  void emit(Uint8List chunk) => _controller.add(chunk);

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    started = true;
    startStreamCalls++;
    activeStreams++;
    return _controller.stream;
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    if (activeStreams > 0) activeStreams--;
    if (stopCompleter != null && !stopCompleter!.isCompleted) {
      return stopCompleter!.future;
    }
    return null;
  }

  @override
  void dispose() {}
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

Future<List<String>> _captureDebugLogs(Future<void> Function() body) async {
  final originalDebugPrint = debugPrint;
  final logs = <String>[];
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) logs.add(message);
  };
  try {
    await body();
  } finally {
    debugPrint = originalDebugPrint;
  }
  return logs;
}

String _quranAyah(int surahNumber, int ayahNumber) {
  final file = File('../database/seeders/data/quran.json');
  final data = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  for (final surah in data.cast<Map<String, dynamic>>()) {
    if (surah['surah_number'] != surahNumber) continue;
    for (final ayah
        in (surah['ayahs'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      if (ayah['ayah_number'] == ayahNumber) {
        return ayah['text_uthmani'] as String;
      }
    }
  }
  throw StateError('Missing Quran ayah $surahNumber:$ayahNumber');
}
