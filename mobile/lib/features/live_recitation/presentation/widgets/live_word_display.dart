import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';

/// Reusable widget displaying expected Quran words with real-time match state.
///
/// Each word is coloured by its [WordMatchResult.type]:
///   - pending   → neutral (default text colour)
///   - match     → green
///   - mismatch  → red
///   - skip      → amber
///
/// Designed to be used by Mutalaah, Hafazan, Murajaah, and future modes.
/// Always renders Quran text via [QuranText] — never plain [Text].
///
/// [words]         — original Uthmani display words (NEVER modified).
/// [matchResults]  — one per word, same length and order as [words].
/// [activePointer] — index of the word currently being listened for.
/// [fontSize]      — defaults to body size; caller can override.
class LiveWordDisplay extends StatelessWidget {
  const LiveWordDisplay({
    required this.words,
    required this.matchResults,
    this.activePointer = 0,
    this.fontSize,
    this.hidePendingWords = false,
    super.key,
  }) : assert(
         words.length == matchResults.length,
         'words and matchResults must have the same length',
       );

  final List<String> words;
  final List<WordMatchResult> matchResults;
  final int activePointer;
  final double? fontSize;
  final bool hidePendingWords;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      textDirection: TextDirection.rtl,
      spacing: 8,
      runSpacing: 12,
      children: [
        for (var i = 0; i < words.length; i++)
          _WordChip(
            word: words[i],
            result: matchResults[i],
            isActive: i == activePointer,
            baseColor: theme.colorScheme.onSurface,
            fontSize: fontSize,
            hidePendingWord: hidePendingWords && matchResults[i].isPending,
          ),
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.word,
    required this.result,
    required this.isActive,
    required this.baseColor,
    required this.hidePendingWord,
    this.fontSize,
  });

  final String word;
  final WordMatchResult result;
  final bool isActive;
  final Color baseColor;
  final bool hidePendingWord;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(result.type, baseColor);
    final underline = isActive && result.isPending;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: underline
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: HifzuPalette.deepPurple, width: 2),
              ),
            )
          : null,
      child: hidePendingWord
          ? Text(
              '•••',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: color.withValues(alpha: 0.54),
                fontSize: fontSize ?? 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            )
          : QuranText(word, size: QuranTextSize.preview, color: color),
    );
  }

  Color _colorForType(WordMatchType type, Color fallback) {
    return switch (type) {
      WordMatchType.match => HifzuPalette.tarteelCorrect,
      WordMatchType.mismatch => HifzuPalette.tarteelStuck,
      WordMatchType.skip => HifzuPalette.tarteelSkipped,
      WordMatchType.pending => fallback,
    };
  }
}
