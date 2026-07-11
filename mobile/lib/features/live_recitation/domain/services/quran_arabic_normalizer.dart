/// Dart port of the PHP QuranTextNormalizer.
///
/// Normalizes Arabic text ONLY for comparison — never for rendering.
/// The original Uthmani text must always remain untouched.
///
/// Normalization order (mirrors the PHP implementation exactly):
///  1. Remove Quran-specific annotations (U+06D6–U+06ED), digits.
///  2. Remove standalone annotation tokens (قلى، صلى، ج، م، س).
///  3. Remove tatweel / kashida (U+0640).
///  4. Normalize contextual superscript alif (ىٰ → ى, يٰ → يا).
///  5. Convert remaining superscript alif (U+0670) to plain alif.
///  6. Strip harakat (U+064B–U+065F).
///  7. Unify alif variants (أ إ آ ٱ → ا).
///  8. Unify waw/ya hamza forms (ؤ → و, ئ → ي).
///  9. Unify ya-maqsurah (ى → ي).
/// 10. Normalize ta-marbuta (ة → ه).
/// 11. Remove standalone hamza (ء → ''): Deepgram Nova-3 omits ء; Uthmani
///     script uses it extensively (interrogative constructs, ءَامَنُوا, etc.).
///     Applied after step 6 so that ءأ patterns first become ءا, then ءا→ا.
/// 12. Remove non-Arabic characters.
/// 13. Collapse whitespace.
abstract final class QuranArabicNormalizer {
  // ── Unicode ranges as RegExp character classes ───────────────────────────

  // Quran annotation marks U+06D6–U+06ED (waqaf, sajdah, rub el-hizb …)
  static final _quranMarks = RegExp(r'[ۖ-ۭ]');

  // Arabic-Indic digits U+0660–U+0669 and Extended U+06F0–U+06F9
  static final _arabicDigits = RegExp(r'[٠-٩۰-۹]');

  // Standard harakat U+064B–U+065F. Superscript alif U+0670 is recited
  // as a dagger alif and must be preserved as an alif before stripping marks.
  static final _harakat = RegExp(r'[ً-ٟ]');

  // Superscript / dagger alif U+0670.
  static final _daggerAlif = RegExp(r'ٰ');

  static final _maqsurahDaggerAlif = RegExp(r'ى[ً-ٟ]*ٰ');
  static final _yaDaggerAlif = RegExp(r'ي[ً-ٟ]*ٰ');

  // Tatweel U+0640
  static final _tatweel = RegExp(r'ـ');

  // Arabic presentation forms U+FB50–U+FDFF, U+FE70–U+FEFF
  static final _presentationForms = RegExp(r'[ﭐ-﷿ﹰ-﻿]');

  // Any character that is NOT a basic Arabic letter U+0600–U+06FF
  // (after all marks/digits have been removed)
  static final _nonArabic = RegExp(r'[^؀-ۿ]');

  static final _multiSpace = RegExp(r'\s+');

  // Western digits U+0030–U+0039.
  static final _westernDigits = RegExp(r'[0-9]');

  // Any character that is not a basic Arabic letter or a harakat mark
  // (U+0600–U+06FF letters, U+064B–U+065F marks).
  static final _nonArabicOrHarakat = RegExp(r'[^؀-ۿً-ٟ]');

  // ── Public API ────────────────────────────────────────────────────────────

  /// Normalize a single word for sequential comparison.
  ///
  /// Both the expected Uthmani word and the STT-received word must be
  /// normalized through this method before equality comparison.
  static String normalizeForComparison(String word) {
    var w = word;
    w = w.replaceAll(_quranMarks, '');
    w = w.replaceAll(_arabicDigits, ' ');
    w = w.replaceAll(_westernDigits, ' ');
    w = w.replaceAll(_tatweel, '');
    w = _normalizeDaggerAlifOrthography(w);
    w = w.replaceAll(_harakat, '');
    w = _unifyLetterVariants(w);
    w = _normalizeKnownUthmaniOrthography(w);
    w = w.replaceAll(_presentationForms, ' ');
    w = w.replaceAll(_nonArabic, ' ');
    w = w.replaceAll(_multiSpace, ' ').trim();

    if (w.isEmpty) return '';

    return w
        .split(' ')
        .where((token) => token.isNotEmpty && !_isAnnotationToken(token))
        .join(' ');
  }

  /// Tokenize a full ayah or multi-ayah text into individual words.
  ///
  /// Applies full normalization, then splits on whitespace. Huruf muqattaʿat
  /// tokens (الٓمٓ, يسٓ, etc.) are expanded to their spoken letter-name forms
  /// (الف لام ميم, يا سين, …) so the sequential matcher can compare them
  /// against STT output word-by-word.
  /// Returns an empty list for blank input.
  static List<String> tokenize(
    String text, {
    int? surahNumber,
    int? ayahNumber,
  }) {
    if (text.trim().isEmpty) return const [];

    final result = <String>[];

    var ayahOffset = 0;
    for (final segment in text.split(RegExp(r'[\r\n]+'))) {
      final currentAyahNumber = ayahNumber == null
          ? null
          : ayahNumber + ayahOffset;
      var tokenIndex = 0;

      for (final raw in segment.split(RegExp(r'\s+'))) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        tokenIndex++;

        final normalized = normalizeForComparison(trimmed);
        if (normalized.isEmpty) continue;

        final spoken = _muqattaatExpansionFor(
          rawToken: trimmed,
          normalizedToken: normalized,
          surahNumber: surahNumber,
          ayahNumber: currentAyahNumber,
          tokenIndex: tokenIndex,
        );
        if (spoken != null) {
          result.addAll(spoken);
        } else {
          result.addAll(
            normalized.split(' ').where((token) => token.isNotEmpty),
          );
        }
      }

      if (segment.trim().isNotEmpty) ayahOffset++;
    }

    return List.unmodifiable(result);
  }

  /// Returns token indexes created by contextual huruf muqattaʿat expansion.
  ///
  /// These indexes are recited letter-by-letter and must remain sequential in
  /// the live matcher; lookahead skip recovery must not jump over them.
  static Set<int> muqattaatTokenIndexes(
    String text, {
    int? surahNumber,
    int? ayahNumber,
  }) {
    final indexes = <int>{};
    var outputIndex = 0;
    var ayahOffset = 0;

    for (final segment in text.split(RegExp(r'[\r\n]+'))) {
      final currentAyahNumber = ayahNumber == null
          ? null
          : ayahNumber + ayahOffset;
      var tokenIndex = 0;

      for (final raw in segment.split(RegExp(r'\s+'))) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        tokenIndex++;

        final normalized = normalizeForComparison(trimmed);
        if (normalized.isEmpty) continue;

        final spoken = _muqattaatExpansionFor(
          rawToken: trimmed,
          normalizedToken: normalized,
          surahNumber: surahNumber,
          ayahNumber: currentAyahNumber,
          tokenIndex: tokenIndex,
        );

        if (spoken != null) {
          for (var i = 0; i < spoken.length; i++) {
            indexes.add(outputIndex + i);
          }
          outputIndex += spoken.length;
        } else {
          outputIndex += normalized
              .split(' ')
              .where((token) => token.isNotEmpty)
              .length;
        }
      }

      if (segment.trim().isNotEmpty) ayahOffset++;
    }

    return Set.unmodifiable(indexes);
  }

  /// Returns the display form(s) of a single raw Uthmani token.
  ///
  /// For huruf muqattaʿat tokens (e.g. الٓمٓ) this returns the spoken
  /// letter names ['الف','لام','ميم'] so that [_displayTokens] in
  /// LiveRecitationPage stays count-aligned with [tokenize].
  /// For all other tokens returns a list containing [rawToken] unchanged.
  static List<String> displayExpansion(
    String rawToken, {
    int? surahNumber,
    int? ayahNumber,
    int? tokenIndex,
  }) {
    final normalized = normalizeForComparison(rawToken);
    final spoken = tokenIndex == null
        ? null
        : _muqattaatExpansionFor(
            rawToken: rawToken,
            normalizedToken: normalized,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            tokenIndex: tokenIndex,
          );
    return spoken ?? [rawToken];
  }

  /// Splits [text] into Uthmani display tokens aligned with [tokenize].
  ///
  /// Recited words keep their original Quran text. Display-only waqaf and
  /// annotation tokens are attached to the nearest recited word so UI word
  /// count stays aligned with the comparison engine.
  static List<String> displayTokens(
    String text, {
    int? surahNumber,
    int? ayahNumber,
  }) {
    final result = <String>[];
    var pendingPrefix = '';

    var ayahOffset = 0;
    for (final segment in text.split(RegExp(r'[\r\n]+'))) {
      final currentAyahNumber = ayahNumber == null
          ? null
          : ayahNumber + ayahOffset;
      var tokenIndex = 0;

      for (final raw in segment.split(RegExp(r'\s+'))) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        tokenIndex++;

        if (isDisplayOnlyToken(trimmed)) {
          if (result.isEmpty) {
            pendingPrefix = _joinDisplayTokens(pendingPrefix, trimmed);
          } else {
            result[result.length - 1] = _joinDisplayTokens(
              result.last,
              trimmed,
            );
          }
          continue;
        }

        final expanded = displayExpansion(
          trimmed,
          surahNumber: surahNumber,
          ayahNumber: currentAyahNumber,
          tokenIndex: tokenIndex,
        );
        if (expanded.isEmpty) continue;

        final first = pendingPrefix.isEmpty
            ? expanded.first
            : _joinDisplayTokens(pendingPrefix, expanded.first);
        result.addAll([first, ...expanded.skip(1)]);
        pendingPrefix = '';
      }

      if (segment.trim().isNotEmpty) ayahOffset++;
    }

    return List.unmodifiable(result);
  }

  /// Returns true when [word] contains explicit short-vowel marks supplied by
  /// the recognizer or a manual transcript.
  static bool hasExplicitHarakat(String word) => _harakat.hasMatch(word);

  /// True when a word has enough short-vowel information that a consonant-only
  /// STT match should be treated carefully if confidence is weak.
  static bool isVowelSensitiveDisplayWord(String word) {
    final signature = harakatSignature(word);
    if (normalizeForComparison(signature).length < 3) return false;

    var shortVowels = 0;
    for (final codePoint in signature.runes) {
      if (_isShortVowelCodePoint(codePoint)) {
        shortVowels++;
      }
    }
    return shortVowels >= 2;
  }

  /// Normalized short-vowel signature used for conservative harakat checking.
  ///
  /// This intentionally keeps base Arabic letters plus U+064B–U+065F marks and
  /// drops Quran annotation marks. It is only used after skeleton equality has
  /// already been established by [normalizeForComparison].
  static String harakatSignature(String word) {
    var w = word;
    w = w.replaceAll(_quranMarks, '');
    w = w.replaceAll(_arabicDigits, ' ');
    w = w.replaceAll(_westernDigits, ' ');
    w = w.replaceAll(_tatweel, '');
    w = w.replaceAll(_daggerAlif, '');
    w = _unifyLetterVariants(w);
    w = _normalizeKnownUthmaniOrthography(w);
    w = w.replaceAll(_presentationForms, ' ');
    w = w.replaceAll(_nonArabicOrHarakat, '');
    w = _normalizeKnownHarakatOrthography(word, w);
    return w;
  }

  /// Returns true when [token] is a standalone Quran annotation token
  /// (ج م لا قلى …) with no actual recitation content.
  static bool isAnnotationToken(String token) => _isAnnotationToken(token);

  /// Returns true when [token] should be treated as display-only — i.e. it
  /// is not a recited word and the comparison engine discards it entirely.
  ///
  /// A token is display-only when [normalizeForComparison] reduces it to an
  /// empty string. This covers two categories:
  ///   - Unicode Quran annotation marks (U+06D6–U+06ED): ۖ ۗ ۘ ۙ ۚ ۛ ۜ ۞ ۩
  ///     and all other characters in that range (waqaf, sajdah, rub el-hizb…).
  ///   - Named annotation tokens: ج م س قلى صلى (waqaf guidance labels).
  ///
  /// Use this — not [isAnnotationToken] — to align display token count with
  /// [tokenize] output so that [LiveWordDisplay] word count matches
  /// [LiveRecitationSession.matchResults] length for all 6,236 Quran ayat.
  static bool isDisplayOnlyToken(String token) {
    final t = token.trim();
    return t.isNotEmpty && normalizeForComparison(t).isEmpty;
  }

  // Huruf muqattaʿat: exact Quran context → spoken letter-name tokens.
  //
  // This must not be keyed by normalized text alone. Ordinary Quran words like
  // أَلَمْ and ٱلْمَرْءِ normalize to strings that collide with muqattaʿat
  // forms, but they are not standalone letter-name recitations.
  static const Map<String, List<String>> _muqattaatSpokenByContext = {
    '2:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '3:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '7:1:1:الٓمٓصٓ': ['الف', 'لام', 'ميم', 'صاد'],
    '10:1:1:الٓر': ['الف', 'لام', 'را'],
    '11:1:1:الٓر': ['الف', 'لام', 'را'],
    '12:1:1:الٓر': ['الف', 'لام', 'را'],
    '13:1:1:الٓمٓر': ['الف', 'لام', 'ميم', 'را'],
    '14:1:1:الٓر': ['الف', 'لام', 'را'],
    '15:1:1:الٓر': ['الف', 'لام', 'را'],
    '19:1:1:كٓهيعٓصٓ': ['كاف', 'ها', 'يا', 'عين', 'صاد'],
    '20:1:1:طه': ['طا', 'ها'],
    '26:1:1:طسٓمٓ': ['طا', 'سين', 'ميم'],
    '27:1:1:طسٓ': ['طا', 'سين'],
    '28:1:1:طسٓمٓ': ['طا', 'سين', 'ميم'],
    '29:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '30:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '31:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '32:1:1:الٓمٓ': ['الف', 'لام', 'ميم'],
    '36:1:1:يسٓ': ['يا', 'سين'],
    '38:1:1:صٓ': ['صاد'],
    '40:1:1:حمٓ': ['حا', 'ميم'],
    '41:1:1:حمٓ': ['حا', 'ميم'],
    '42:1:1:حمٓ': ['حا', 'ميم'],
    '42:2:1:عٓسٓقٓ': ['عين', 'سين', 'قاف'],
    '43:1:1:حمٓ': ['حا', 'ميم'],
    '44:1:1:حمٓ': ['حا', 'ميم'],
    '45:1:1:حمٓ': ['حا', 'ميم'],
    '46:1:1:حمٓ': ['حا', 'ميم'],
    '50:1:1:قٓ': ['قاف'],
    '68:1:1:نٓ': ['نون'],
  };

  // ── Private helpers ───────────────────────────────────────────────────────

  static String _unifyLetterVariants(String word) {
    return word
        .replaceAll('ٱ', 'ا') // Alef Wasla U+0671 → Alef
        .replaceAll('أ', 'ا') // Alef with hamza above
        .replaceAll('إ', 'ا') // Alef with hamza below
        .replaceAll('آ', 'ا') // Alef with madda above
        .replaceAll('ؤ', 'و') // Waw with hamza above U+0624 → Waw
        .replaceAll('ئ', 'ي') // Ya with hamza above U+0626 → Ya
        .replaceAll('ى', 'ي') // Ya maqsurah → Ya
        .replaceAll('ة', 'ه') // Ta marbuta → Ha
        // Standalone hamza (U+0621) cleanup — must run AFTER all alef-form
        // substitutions above so that ءأ (hamza+alef-with-hamza) becomes ءا
        // before this rule fires. Deepgram Nova-3 does not output ء.
        .replaceAll('ءا', 'ا') // Interrogative/Uthmani hamza+alef → alef
        .replaceAll('ء', ''); // Remove remaining standalone hamza
  }

  static String _normalizeKnownUthmaniOrthography(String word) {
    return word
        .replaceAll('صلواه', 'صلاه')
        .replaceAll('زكواه', 'زكاه')
        .replaceAll('حيواه', 'حياه')
        .replaceAll('رحمان', 'رحمن')
        .replaceAll('ذالكم', 'ذلكم')
        .replaceAll('ذالك', 'ذلك')
        .replaceAll('سماات', 'سماوات');
  }

  static String _normalizeKnownHarakatOrthography(
    String original,
    String signature,
  ) {
    if (normalizeForComparison(original) != 'عبدتم') {
      return signature;
    }

    // Al-Kafirun 109:4 is stored in Uthmani form as عَبَدتُّمْ. Common STT
    // and teaching pronunciation surface it as عَبَدْتُمْ / abadtum. Treat the
    // dal-sukun + ta form and the Uthmani ta-shadda form as equivalent for the
    // harakat advisory layer only; the rendered Quran text stays untouched.
    return signature.replaceAll('دْت', 'دت').replaceAll('دتّ', 'دت');
  }

  static bool _isShortVowelCodePoint(int codePoint) {
    return codePoint == 0x064e || // fatha
        codePoint == 0x064f || // damma
        codePoint == 0x0650 || // kasra
        codePoint == 0x064b || // fathatan
        codePoint == 0x064c || // dammatan
        codePoint == 0x064d; // kasratan
  }

  static String _normalizeDaggerAlifOrthography(String word) {
    return word
        .replaceAll(_maqsurahDaggerAlif, 'ى')
        .replaceAll(_yaDaggerAlif, 'يا')
        .replaceAll(_daggerAlif, 'ا');
  }

  static List<String>? _muqattaatExpansionFor({
    required String rawToken,
    required String normalizedToken,
    required int? surahNumber,
    required int? ayahNumber,
    required int tokenIndex,
  }) {
    if (surahNumber == null || ayahNumber == null) return null;
    final key = '$surahNumber:$ayahNumber:$tokenIndex:$rawToken';
    final spoken = _muqattaatSpokenByContext[key];
    if (spoken == null) return null;
    if (normalizedToken.isEmpty) return null;
    return spoken;
  }

  static bool _isAnnotationToken(String token) {
    var arabicOnly = token;
    arabicOnly = arabicOnly.replaceAll(_quranMarks, '');
    arabicOnly = arabicOnly.replaceAll(_arabicDigits, '');
    arabicOnly = arabicOnly.replaceAll(_westernDigits, '');
    arabicOnly = arabicOnly.replaceAll(_tatweel, '');
    arabicOnly = _normalizeDaggerAlifOrthography(arabicOnly);
    arabicOnly = arabicOnly.replaceAll(_harakat, '');
    arabicOnly = _unifyLetterVariants(arabicOnly);
    arabicOnly = _normalizeKnownUthmaniOrthography(arabicOnly);
    arabicOnly = arabicOnly.replaceAll(_presentationForms, '');
    arabicOnly = arabicOnly.replaceAll(_nonArabic, '');

    return RegExp(r'^(?:قلي|صلي|[جمس])$').hasMatch(arabicOnly);
  }

  static String _joinDisplayTokens(String first, String second) {
    if (first.isEmpty) return second;
    if (second.isEmpty) return first;
    return '$first $second';
  }
}
