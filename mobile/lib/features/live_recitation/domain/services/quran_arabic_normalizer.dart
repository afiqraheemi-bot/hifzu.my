/// Dart port of the PHP QuranTextNormalizer.
///
/// Normalizes Arabic text ONLY for comparison — never for rendering.
/// The original Uthmani text must always remain untouched.
///
/// Normalization order (mirrors the PHP implementation exactly):
///  1. Remove Quran-specific annotations (U+06D6–U+06ED), digits.
///  2. Remove standalone annotation tokens (قلى، صلى، ج، م، س).
///  3. Remove tatweel / kashida (U+0640).
///  4. Convert superscript alif (U+0670) to plain alif.
///  5. Strip harakat (U+064B–U+065F).
///  6. Unify alif variants (أ إ آ ٱ → ا).
///  7. Unify waw/ya hamza forms (ؤ → و, ئ → ي).
///  8. Unify ya-maqsurah (ى → ي).
///  9. Normalize ta-marbuta (ة → ه).
/// 10. Remove standalone hamza (ء → ''): Deepgram Nova-3 omits ء; Uthmani
///     script uses it extensively (interrogative constructs, ءَامَنُوا, etc.).
///     Applied after step 6 so that ءأ patterns first become ءا, then ءا→ا.
/// 11. Remove non-Arabic characters.
/// 12. Collapse whitespace.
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

  // Tatweel U+0640
  static final _tatweel = RegExp(r'ـ');

  // Arabic presentation forms U+FB50–U+FDFF, U+FE70–U+FEFF
  static final _presentationForms = RegExp(r'[ﭐ-﷿ﹰ-﻿]');

  // Any character that is NOT a basic Arabic letter U+0600–U+06FF
  // (after all marks/digits have been removed)
  static final _nonArabic = RegExp(r'[^؀-ۿ]');

  static final _multiSpace = RegExp(r'\s+');

  // ── Public API ────────────────────────────────────────────────────────────

  /// Normalize a single word for sequential comparison.
  ///
  /// Both the expected Uthmani word and the STT-received word must be
  /// normalized through this method before equality comparison.
  static String normalizeForComparison(String word) {
    var w = word;
    w = w.replaceAll(_quranMarks, '');
    w = w.replaceAll(_arabicDigits, ' ');
    w = w.replaceAll(RegExp(r'[0-9]'), ' ');
    w = w.replaceAll(_tatweel, '');
    w = w.replaceAll(_daggerAlif, 'ا');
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
  static List<String> tokenize(String text) {
    if (text.trim().isEmpty) return const [];

    final t = normalizeForComparison(text);

    if (t.isEmpty) return const [];

    final result = <String>[];
    for (final token in t.split(' ')) {
      if (token.isEmpty) continue;
      final spoken = _muqattaatSpokenForms[token];
      if (spoken != null) {
        result.addAll(spoken);
      } else {
        result.add(token);
      }
    }
    return result;
  }

  /// Returns the display form(s) of a single raw Uthmani token.
  ///
  /// For huruf muqattaʿat tokens (e.g. الٓمٓ) this returns the spoken
  /// letter names ['الف','لام','ميم'] so that [_displayTokens] in
  /// LiveRecitationPage stays count-aligned with [tokenize].
  /// For all other tokens returns a list containing [rawToken] unchanged.
  static List<String> displayExpansion(String rawToken) {
    final normalized = normalizeForComparison(rawToken);
    final spoken = _muqattaatSpokenForms[normalized];
    return spoken ?? [rawToken];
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

  // Huruf muqattaʿat: normalized compact form → spoken letter-name tokens.
  // Normalization strips U+0653 (maddah, in harakat range U+064B–U+065F),
  // so e.g. الٓمٓ → الم after normalizeForComparison.
  // Surah 42 has two muqattaʿat ayahs: 42:1 "حمٓ" → حم, 42:2 "عٓسٓقٓ" → عسق.
  static const Map<String, List<String>> _muqattaatSpokenForms = {
    'الم':   ['الف', 'لام', 'ميم'],
    'المص':  ['الف', 'لام', 'ميم', 'صاد'],
    'الر':   ['الف', 'لام', 'را'],
    'المر':  ['الف', 'لام', 'ميم', 'را'],
    'كهيعص': ['كاف', 'ها', 'يا', 'عين', 'صاد'],
    'طه':    ['طا', 'ها'],
    'طسم':   ['طا', 'سين', 'ميم'],
    'طس':    ['طا', 'سين'],
    'يس':    ['يا', 'سين'],
    'ص':     ['صاد'],
    'حم':    ['حا', 'ميم'],
    'عسق':   ['عين', 'سين', 'قاف'],
    'ق':     ['قاف'],
    'ن':     ['نون'],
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
    return word.replaceAll('رحمان', 'رحمن');
  }

  static bool _isAnnotationToken(String token) {
    var arabicOnly = token;
    arabicOnly = arabicOnly.replaceAll(_quranMarks, '');
    arabicOnly = arabicOnly.replaceAll(_arabicDigits, '');
    arabicOnly = arabicOnly.replaceAll(RegExp(r'[0-9]'), '');
    arabicOnly = arabicOnly.replaceAll(_tatweel, '');
    arabicOnly = arabicOnly.replaceAll(_daggerAlif, 'ا');
    arabicOnly = arabicOnly.replaceAll(_harakat, '');
    arabicOnly = _unifyLetterVariants(arabicOnly);
    arabicOnly = _normalizeKnownUthmaniOrthography(arabicOnly);
    arabicOnly = arabicOnly.replaceAll(_presentationForms, '');
    arabicOnly = arabicOnly.replaceAll(_nonArabic, '');

    return RegExp(r'^(?:قلي|صلي|[جمس])$').hasMatch(arabicOnly);
  }
}
