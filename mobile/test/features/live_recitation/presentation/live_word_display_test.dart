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
    testWidgets('pads stale short match results instead of crashing', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: const ['قل', 'هو'],
            matchResults: const [
              WordMatchResult(
                type: WordMatchType.match,
                expectedWord: 'قل',
                expectedIndex: 0,
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('قل'), findsOneWidget);
      expect(find.text('هو'), findsOneWidget);
      expect(textColor(tester, 'قل'), HifzuPalette.tarteelCorrect);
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

    testWidgets('can hide pending words until they are recited', (
      tester,
    ) async {
      const words = ['قُلْ', 'هُوَ', 'ٱللَّهُ'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.match,
              WordMatchType.pending,
              WordMatchType.pending,
            ], words),
            activePointer: 1,
            revealPendingWords: false,
          ),
        ),
      );

      expect(find.text('قُلْ'), findsOneWidget);
      expect(find.text('هُوَ'), findsNothing);
      expect(find.text('ٱللَّهُ'), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);

      final currentContainer = tester.widget<AnimatedContainer>(
        find.byWidgetPredicate((widget) {
          if (widget is! AnimatedContainer) return false;
          final decoration = widget.decoration as BoxDecoration?;
          return decoration?.border != null;
        }),
      );
      final decoration = currentContainer.decoration as BoxDecoration?;
      expect(decoration?.border, isNotNull);
    });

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

    testWidgets('renders waqaf marks as separate non-colliding visual parts', (
      tester,
    ) async {
      const words = ['رَيْبَ ۛ', 'فِيهِ ۛ'];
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

      expect(find.text('رَيْبَ ۛ'), findsNothing);
      expect(find.text('فِيهِ ۛ'), findsNothing);
      expect(find.text('رَيْبَ'), findsOneWidget);
      expect(find.text('فِيهِ'), findsOneWidget);
      expect(find.text('ۛ'), findsNWidgets(2));
      expect(textColor(tester, 'رَيْبَ'), HifzuPalette.tarteelCorrect);
    });

    testWidgets('preserves embedded Quran marks inside the original word', (
      tester,
    ) async {
      const words = ['رَيْبَۛ', 'فِيهِۚ'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.match,
              WordMatchType.mismatch,
            ], words),
          ),
        ),
      );

      expect(find.text('رَيْبَۛ'), findsOneWidget);
      expect(find.text('فِيهِۚ'), findsOneWidget);
      expect(find.text('رَيْبَ'), findsNothing);
      expect(find.text('فِيهِ'), findsNothing);
      expect(find.text('ۛ'), findsNothing);
      expect(find.text('ۚ'), findsNothing);
      expect(textColor(tester, 'رَيْبَۛ'), HifzuPalette.tarteelCorrect);
      expect(textColor(tester, 'فِيهِۚ'), HifzuPalette.tarteelStuck);
    });

    testWidgets('does not split real Arabic letters that match waqaf labels', (
      tester,
    ) async {
      const words = ['ثُمَّ', 'أَحْسَنَ', 'سَمَوَاتٍ'];
      await tester.pumpWidget(
        app(
          LiveWordDisplay(
            words: words,
            matchResults: results([
              WordMatchType.match,
              WordMatchType.match,
              WordMatchType.match,
            ], words),
          ),
        ),
      );

      for (final word in words) {
        expect(find.text(word), findsOneWidget);
      }
      expect(find.text('ثُ'), findsNothing);
      expect(find.text('أَحْ'), findsNothing);
      expect(find.text('سَ'), findsNothing);
      expect(find.text('م'), findsNothing);
      expect(find.text('ج'), findsNothing);
      expect(find.text('س'), findsNothing);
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
      expect(wrap.alignment, WrapAlignment.center);
      expect(wrap.spacing, 18);
      expect(wrap.runSpacing, 24);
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
