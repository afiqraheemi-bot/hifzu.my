// Golden regression suite for the Live Recitation engine.
//
// Each test runs a known Deepgram transcript fixture through the full
// normalizer → sequencer pipeline and asserts the expected match results.
//
// To add a real recording:
//   1. Record the ayah and run it through Deepgram Nova-3 Arabic.
//   2. Capture the `words` array from the response.
//   3. Add a new TranscriptFixture to fixtures/quran_fixtures.dart.
//   4. Add a test below using runGoldenFixture(yourFixture).
//
// No audio files are stored in this directory — only transcript JSON fixtures.
import 'package:flutter_test/flutter_test.dart';
import 'fixtures/quran_fixtures.dart';
import 'helpers/golden_session_runner.dart';

void main() {
  group('Golden — Al-Ikhlas (112)', () {
    test('112:1 correct recitation produces all-match results', () {
      runGoldenFixture(alIkhlasAyah1Perfect);
    });

    test('112:1 with هو skipped produces skip at index 1', () {
      runGoldenFixture(alIkhlasAyah1Skipped);
    });
  });

  group('Golden — Al-Fatihah (1)', () {
    test('1:1 Basmala correct recitation — alef-wasla handled', () {
      runGoldenFixture(alFatihahBasmala);
    });
  });

  group('Golden — Al-Kafirun (109)', () {
    test('109:1 يَـٰٓأَيُّهَا split across two Deepgram tokens', () {
      runGoldenFixture(alKafirunAyah1SplitPhrase);
    });
  });
}
