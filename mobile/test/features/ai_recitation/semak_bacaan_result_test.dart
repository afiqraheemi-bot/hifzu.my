import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/presentation/widgets/semak_bacaan_result.dart';

// Helpers ----------------------------------------------------------------

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

RecitationAssessment _assessment({
  required double score,
  List<RecitationWordAssessment> words = const [],
  List<RecitationErrorLocation> errors = const [],
  List<RecitationAyahAssessment> ayahs = const [],
  List<RecitationTajwidNote> tajwidNotes = const [],
  bool usedBrowserSttFallback = false,
}) => RecitationAssessment(
  targetText: 'قل هو الله أحد',
  transcript: 'قل هو الله أحد',
  accuracyScore: score,
  words: words,
  errors: errors,
  ayahs: ayahs,
  tajwidNotes: tajwidNotes,
  usedBrowserSttFallback: usedBrowserSttFallback,
);

RecitationWordAssessment _word({
  required int index,
  required bool isCorrect,
  String target = 'الله',
}) => RecitationWordAssessment(
  index: index,
  isCorrect: isCorrect,
  target: target,
  spoken: isCorrect ? target : 'اللا',
  errorType: isCorrect ? null : 'incorrect_word',
  severity: isCorrect ? null : 'warning',
);

RecitationAyahAssessment _ayah({
  required int number,
  required String status,
  List<RecitationErrorLocation> errors = const [],
  List<RecitationTajwidNote> tajwidNotes = const [],
}) => RecitationAyahAssessment(
  ayah: number,
  targetText: 'الله أحد',
  spokenText: 'الله أحد',
  status: status,
  confidence: 0.9,
  words: const [],
  errors: errors,
  tajwidNotes: tajwidNotes,
);

RecitationErrorLocation _error(String type) => RecitationErrorLocation(
  index: 0,
  ayah: 1,
  target: 'الله',
  spoken: 'اللا',
  errorType: type,
  severity: 'critical',
);

// Tests ------------------------------------------------------------------

void main() {
  group('SemakBacaanResult — tier labels', () {
    testWidgets('score ≥ 90 shows Mantap', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 95))),
      );
      await tester.pumpAndSettle(); // wait for score count-up animation
      expect(find.text('Ketepatan hafazan · Mantap'), findsOneWidget);
      expect(find.text('95%'), findsOneWidget);
    });

    testWidgets('score 75–89 shows Hampir tepat', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 80))),
      );
      expect(find.text('Ketepatan hafazan · Hampir tepat'), findsOneWidget);
    });

    testWidgets('score 50–74 shows Perlu latihan', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 60))),
      );
      expect(find.text('Ketepatan hafazan · Perlu latihan'), findsOneWidget);
    });

    testWidgets('score < 50 shows Cuba semula', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 30))),
      );
      expect(find.text('Ketepatan hafazan · Cuba semula'), findsOneWidget);
    });

    testWidgets('score exactly 90 is Mantap not Hampir tepat', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 90))),
      );
      expect(find.text('Ketepatan hafazan · Mantap'), findsOneWidget);
      expect(find.text('Ketepatan hafazan · Hampir tepat'), findsNothing);
    });

    testWidgets('score exactly 50 is Perlu latihan not Cuba semula', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 50))),
      );
      expect(find.text('Ketepatan hafazan · Perlu latihan'), findsOneWidget);
      expect(find.text('Ketepatan hafazan · Cuba semula'), findsNothing);
    });

    testWidgets('shows scope note separating hafazan accuracy from tajwid', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 95))),
      );
      expect(
        find.text(
          'Semakan ini menilai hafazan, susunan ayat dan lafaz utama. Semakan tajwid terperinci akan ditambah baik pada fasa seterusnya.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows tajwid and harakat notes as advisory only', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(
              score: 100,
              tajwidNotes: const [
                RecitationTajwidNote(
                  index: 0,
                  ayah: 1,
                  target: 'عَلِمَ',
                  spoken: 'عَلَمَ',
                  noteType: 'harakat',
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Tajwid/harakat: nasihat sahaja'), findsWidgets);
      expect(find.text('Perlu diperbaiki'), findsNothing);
    });

    testWidgets('low confidence shows retry recommendation without errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(
              score: 0,
              ayahs: [_ayah(number: 1, status: 'low_confidence')],
            ),
          ),
        ),
      );
      expect(find.text('Keyakinan rendah, sila cuba semula.'), findsOneWidget);
      expect(find.text('Perlu diperbaiki'), findsNothing);
    });
  });

  group('SemakBacaanResult — flat error list (showAyahBreakdown=false)', () {
    testWidgets('missing_word error shows Kesalahan Lafaz group', (
      tester,
    ) async {
      final ayah = _ayah(
        number: 1,
        status: 'partial',
        errors: [_error('missing_word')],
      );
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(assessment: _assessment(score: 75, ayahs: [ayah])),
        ),
      );
      expect(find.text('PERLU DIPERBAIKI'), findsNothing);
      expect(find.text('Kesalahan Lafaz'), findsOneWidget);
      expect(find.text('Kritikal'), findsOneWidget);
      expect(find.text('Perkataan tertinggal'), findsOneWidget);
      expect(find.text('Dijangka'), findsOneWidget);
      expect(find.text('Dikesan'), findsOneWidget);
      expect(
        find.text('Sebab: Perkataan sasaran tidak dikesan dalam bacaan.'),
        findsOneWidget,
      );
      expect(find.text('Tahap: Kritikal'), findsOneWidget);
    });

    testWidgets('pronunciation_uncertainty error uses warning background', (
      tester,
    ) async {
      final ayah = _ayah(
        number: 1,
        status: 'partial',
        errors: [_error('pronunciation_uncertainty')],
      );
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(assessment: _assessment(score: 80, ayahs: [ayah])),
        ),
      );
      expect(find.text('Sebutan kurang pasti'), findsOneWidget);

      // Verify it renders without overflow.
      expect(tester.takeException(), isNull);
    });

    testWidgets('no errors shows no Perlu diperbaiki section', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 100))),
      );
      expect(find.text('Perlu diperbaiki'), findsNothing);
    });
  });

  group('SemakBacaanResult — ayah breakdown (showAyahBreakdown=true)', () {
    testWidgets('shows Butiran ayah section with ayah tiles', (tester) async {
      final ayahs = [
        _ayah(number: 1, status: 'correct'),
        _ayah(number: 2, status: 'partial', errors: [_error('missing_word')]),
      ];
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(score: 70, ayahs: ayahs),
            showAyahBreakdown: true,
          ),
        ),
      );
      expect(find.text('Butiran ayah'), findsOneWidget);
      expect(find.text('Ayah 1'), findsOneWidget);
      expect(find.text('Ayah 2'), findsOneWidget);
      // Flat error section must NOT appear when breakdown is shown.
      expect(find.text('Perlu diperbaiki'), findsNothing);
    });

    testWidgets('correct ayah shows Betul pill', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(
              score: 100,
              ayahs: [_ayah(number: 1, status: 'correct')],
            ),
            showAyahBreakdown: true,
          ),
        ),
      );
      expect(find.text('Betul'), findsOneWidget);
    });

    testWidgets('incorrect ayah shows Perlu baiki pill', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(
              score: 30,
              ayahs: [
                _ayah(
                  number: 1,
                  status: 'incorrect',
                  errors: [_error('missing_word')],
                ),
              ],
            ),
            showAyahBreakdown: true,
          ),
        ),
      );
      expect(find.text('Perlu baiki'), findsOneWidget);
      await tester.tap(find.text('Ayah 1'));
      await tester.pumpAndSettle();
      expect(
        find.text('Sebab: Perkataan sasaran tidak dikesan dalam bacaan.'),
        findsOneWidget,
      );
      expect(
        find.text('Tahap: Kritikal · Perkataan tertinggal'),
        findsOneWidget,
      );
    });

    testWidgets('partial ayah shows Semak pill', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(
              score: 60,
              ayahs: [
                _ayah(
                  number: 1,
                  status: 'partial',
                  errors: [_error('missing_word')],
                ),
              ],
            ),
            showAyahBreakdown: true,
          ),
        ),
      );
      expect(find.text('Semak'), findsOneWidget);
    });
  });

  group('SemakBacaanResult — edge cases', () {
    testWidgets('empty assessment renders without crash', (tester) async {
      await tester.pumpWidget(
        _wrap(SemakBacaanResult(assessment: _assessment(score: 0))),
      );
      expect(tester.takeException(), isNull);
      // Score 0 (<75) shows the retry-prompt empty state.
      expect(
        find.text(
          'Tiada kesalahan dikesan. Cuba rakam semula untuk hasil yang lebih tepat.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('showAyahBreakdown=true with no ayahs shows no sections', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SemakBacaanResult(
            assessment: _assessment(score: 50),
            showAyahBreakdown: true,
          ),
        ),
      );
      expect(find.text('Butiran ayah'), findsNothing);
      expect(find.text('Perlu diperbaiki'), findsNothing);
    });
  });

  group('SemakBacaanResult — confidence calibration', () {
    testWidgets(
      'short ayah with few detected words shows Kurang jelas tier and uncertain banner',
      (tester) async {
        // 3 words detected, only 1 correct, no explicit critical errors
        // — matches the Al-Kafirun "1 daripada 3" problem case.
        final words = [
          _word(index: 0, isCorrect: true),
          _word(index: 1, isCorrect: false),
          _word(index: 2, isCorrect: false),
        ];
        await tester.pumpWidget(
          _wrap(SemakBacaanResult(assessment: _assessment(score: 25, words: words))),
        );
        // Tier must be soft amber, not punitive "Cuba semula".
        expect(find.text('Ketepatan hafazan · Kurang jelas'), findsOneWidget);
        expect(find.text('Ketepatan hafazan · Cuba semula'), findsNothing);
        // Uncertainty banner must appear.
        expect(
          find.text(
            'AI hanya mengesan sebahagian bacaan. Cuba rakam semula untuk semakan yang lebih tepat.',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'low confidence result shows Kurang jelas tier not Cuba semula',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            SemakBacaanResult(
              assessment: _assessment(
                score: 0,
                ayahs: [_ayah(number: 1, status: 'low_confidence')],
              ),
            ),
          ),
        );
        expect(find.text('Ketepatan hafazan · Kurang jelas'), findsOneWidget);
        expect(find.text('Ketepatan hafazan · Cuba semula'), findsNothing);
        // Low-confidence banner (new actionable text).
        expect(
          find.text(
            'Bacaan kurang jelas dikesan. Cuba rakam semula dengan suara lebih dekat ke mikrofon.',
          ),
          findsOneWidget,
        );
        // Pinned legacy warning must still appear.
        expect(find.text('Keyakinan rendah, sila cuba semula.'), findsOneWidget);
      },
    );

    testWidgets(
      'short ayah with explicit critical errors still shows Cuba semula not Kurang jelas',
      (tester) async {
        // Critical errors are present — the low score is warranted.
        final words = [
          _word(index: 0, isCorrect: true),
          _word(index: 1, isCorrect: false),
          _word(index: 2, isCorrect: false),
        ];
        await tester.pumpWidget(
          _wrap(
            SemakBacaanResult(
              assessment: _assessment(
                score: 25,
                words: words,
                ayahs: [
                  _ayah(
                    number: 1,
                    status: 'partial',
                    errors: [_error('missing_word')],
                  ),
                ],
              ),
            ),
          ),
        );
        // hasCriticalErrors = true → uncertain flag suppressed.
        expect(find.text('Ketepatan hafazan · Cuba semula'), findsOneWidget);
        expect(find.text('Ketepatan hafazan · Kurang jelas'), findsNothing);
        // The critical error section must still render.
        expect(find.text('Kesalahan Lafaz'), findsOneWidget);
        expect(find.text('Kritikal'), findsOneWidget);
      },
    );

    testWidgets(
      'high-confidence correct result shows Mantap and positive coach message',
      (tester) async {
        final words = List.generate(
          6,
          (i) => _word(index: i, isCorrect: true),
        );
        await tester.pumpWidget(
          _wrap(SemakBacaanResult(assessment: _assessment(score: 96, words: words))),
        );
        await tester.pumpAndSettle();
        expect(find.text('Ketepatan hafazan · Mantap'), findsOneWidget);
        expect(find.text('MasyaAllah!'), findsOneWidget);
        expect(find.text('Ketepatan hafazan · Kurang jelas'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'browser STT fallback assessment shows fallback disclosure card',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            SemakBacaanResult(
              assessment: _assessment(score: 80, usedBrowserSttFallback: true),
            ),
          ),
        );
        expect(
          find.text(
            'Semakan dibuat menggunakan pengecaman peranti. Keputusan mungkin kurang tepat.',
          ),
          findsOneWidget,
        );
        // Score 80 is still a valid Hampir tepat — fallback doesn't change tier.
        expect(find.text('Ketepatan hafazan · Hampir tepat'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
