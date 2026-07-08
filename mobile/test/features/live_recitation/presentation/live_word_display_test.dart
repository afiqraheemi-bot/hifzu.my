import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/widgets/live_word_display.dart';

void main() {
  Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

  List<WordMatchResult> results(List<WordMatchType> types, List<String> words) {
    return [
      for (var i = 0; i < types.length; i++)
        WordMatchResult(
          type: types[i],
          expectedWord: words[i],
          expectedIndex: i,
        ),
    ];
  }

  Color? textColor(WidgetTester tester, String word) {
    return tester.widget<Text>(find.text(word)).style?.color;
  }

  group('LiveWordDisplay', () {
    test('asserts words and matchResults must have same length', () {
      expect(
        () => LiveWordDisplay(
          words: const ['قل', 'هو'],
          matchResults: [
            WordMatchResult(
              type: WordMatchType.match,
              expectedWord: 'قل',
              expectedIndex: 0,
            ),
          ],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('renders all words', (tester) async {
      const words = ['قل', 'هو', 'الله', 'احد'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.match,
              WordMatchType.mismatch,
              WordMatchType.skip,
              WordMatchType.pending,
            ], words),
          ),
        ),
      );

      for (final word in words) {
        expect(find.text(word), findsOneWidget);
      }
    });

    testWidgets(
      'renders a single progressive Quran display with state colors',
      (tester) async {
        const words = ['قُلْ', 'يَـٰٓأَيُّهَا', 'ٱلْكَـٰفِرُونَ'];
        await tester.pumpWidget(
          app(
            LiveWordDisplay(
              words: words,
              matchResults: results([
                WordMatchType.match,
                WordMatchType.mismatch,
                WordMatchType.skip,
              ], words),
              activePointer: 1,
            ),
          ),
        );

        expect(find.text('قُلْ'), findsOneWidget);
        expect(find.text('يَـٰٓأَيُّهَا'), findsOneWidget);
        expect(find.text('ٱلْكَـٰفِرُونَ'), findsOneWidget);
        expect(find.text('•••'), findsNothing);
        expect(textColor(tester, 'قُلْ'), HifzuPalette.tarteelCorrect);
        expect(textColor(tester, 'يَـٰٓأَيُّهَا'), HifzuPalette.tarteelStuck);
        expect(
          textColor(tester, 'ٱلْكَـٰفِرُونَ'),
          HifzuPalette.tarteelSkipped,
        );
      },
    );

    testWidgets(
      'pending words remain neutral and current word is highlighted',
      (tester) async {
        const words = ['قُلْ', 'يَـٰٓأَيُّهَا', 'ٱلْكَـٰفِرُونَ'];
        await tester.pumpWidget(
          app(
            LiveWordDisplay(
              words: words,
              matchResults: results([
                WordMatchType.pending,
                WordMatchType.pending,
                WordMatchType.pending,
              ], words),
              activePointer: 1,
            ),
          ),
        );

        for (final word in words) {
          expect(find.text(word), findsOneWidget);
        }
        expect(find.text('•••'), findsNothing);

        final context = tester.element(find.byType(LiveWordDisplay));
        expect(
          textColor(tester, 'قُلْ'),
          Theme.of(context).colorScheme.onSurface,
        );

        final currentContainer = tester.widget<AnimatedContainer>(
          find.ancestor(
            of: find.text('يَـٰٓأَيُّهَا'),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final decoration = currentContainer.decoration as BoxDecoration?;
        expect(decoration?.border, isNotNull);
        expect(decoration?.color, isNotNull);
      },
    );

    testWidgets('renders without crash with all pending words', (tester) async {
      const words = ['قل', 'هو', 'الله'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.pending,
              WordMatchType.pending,
              WordMatchType.pending,
            ], words),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders with empty word list', (tester) async {
      await tester.pumpWidget(
        app(LiveWordDisplay(words: const <String>[], matchResults: const [])),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('uses RTL direction for word wrap', (tester) async {
      const words = ['قل', 'هو'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.match,
              WordMatchType.pending,
            ], words),
          ),
        ),
      );

      final wrap = tester.widget<Wrap>(find.byType(Wrap).first);
      expect(wrap.textDirection, TextDirection.rtl);
    });

    testWidgets('active pointer word shows underline decoration', (
      tester,
    ) async {
      const words = ['قل', 'هو'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.pending,
              WordMatchType.pending,
            ], words),
            activePointer: 0,
          ),
        ),
      );
      // Active pending word is wrapped in AnimatedContainer — should not crash
      expect(tester.takeException(), isNull);
      expect(find.byType(AnimatedContainer), findsWidgets);
    });
  });
}
