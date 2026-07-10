import 'package:flutter/material.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

/// Reusable widget displaying expected Quran words with real-time match state.
///
/// Each word is coloured by its [WordMatchResult.type]:
///   - pending   → neutral (default text colour)
///   - match     → green
///   - mismatch  → red
///   - skip      → muted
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
    this.revealPendingWords = true,
    super.key,
  });

  final List<String> words;
  final List<WordMatchResult> matchResults;
  final int activePointer;
  final bool revealPendingWords;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alignedResults = _alignedResults();
    final safePointer = words.isEmpty
        ? -1
        : activePointer.clamp(0, words.length - 1);

    return Wrap(
      textDirection: TextDirection.rtl,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: 18,
      runSpacing: 24,
      children: [
        for (var i = 0; i < words.length; i++)
          _WordChip(
            word: words[i],
            result: alignedResults[i],
            isActive: i == safePointer,
            revealPendingWords: revealPendingWords,
            baseColor: theme.colorScheme.onSurface,
          ),
      ],
    );
  }

  List<WordMatchResult> _alignedResults() {
    if (matchResults.length == words.length) return matchResults;

    return List.generate(words.length, (index) {
      if (index < matchResults.length) {
        final result = matchResults[index];
        if (result.expectedIndex == index) return result;
      }
      return WordMatchResult.pending(words[index], index);
    });
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.word,
    required this.result,
    required this.isActive,
    required this.revealPendingWords,
    required this.baseColor,
  });

  final String word;
  final WordMatchResult result;
  final bool isActive;
  final bool revealPendingWords;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(result.type, baseColor);
    final isCurrent = isActive && result.isPending;
    final shouldHideWord = result.isPending && !revealPendingWords;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: isCurrent
          ? BoxDecoration(
              color: HifzuPalette.deepPurple.withValues(alpha: 0.08),
              border: Border(
                bottom: BorderSide(color: HifzuPalette.deepPurple, width: 2),
              ),
            )
          : null,
      child: shouldHideWord
          ? const SizedBox(width: 42, height: 42)
          : _QuranWordWithMarkers(word: word, color: color),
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

class _QuranWordWithMarkers extends StatelessWidget {
  const _QuranWordWithMarkers({required this.word, required this.color});

  final String word;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final parts = _splitDisplayParts(word);
    if (parts.length == 1 && !parts.single.isMarker) {
      return QuranText(parts.single.text, color: color);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          for (final part in parts)
            if (part.isMarker)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  part.text,
                  textDirection: TextDirection.rtl,
                  style: QuranText.style().copyWith(
                    color: color.withValues(alpha: 0.78),
                    fontSize: 22,
                    height: 1.15,
                  ),
                ),
              )
            else
              QuranText(part.text, color: color),
        ],
      ),
    );
  }
}

class _DisplayPart {
  const _DisplayPart(this.text, {required this.isMarker});

  final String text;
  final bool isMarker;
}

List<_DisplayPart> _splitDisplayParts(String value) {
  final parts = <_DisplayPart>[];

  void addText(String text) {
    if (text.isEmpty) return;
    if (QuranArabicNormalizer.isDisplayOnlyToken(text)) {
      parts.add(_DisplayPart(text, isMarker: true));
    } else {
      parts.add(_DisplayPart(text, isMarker: false));
    }
  }

  for (final part in value.split(RegExp(r'\s+'))) {
    addText(part.trim());
  }

  return parts.isEmpty ? [_DisplayPart(value, isMarker: false)] : parts;
}
