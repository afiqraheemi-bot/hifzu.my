<?php

namespace App\Modules\AI\Application\Services;

/**
 * Centralised Quran text normalization service.
 *
 * Normalizes both target Quran text (Uthmani script with diacritics, waqaf
 * marks, verse numbers, etc.) and raw STT transcripts into a comparable form.
 *
 * Normalization priority (applied in order):
 *  1. Remove Quran-specific annotations (waqaf signs, sajdah, rub el-hizb,
 *     ayah-end marks, verse numbers in Arabic/Indic/Western digits).
 *  2. Remove standalone annotation tokens (م ج لا قلى صلى …).
 *  3. Remove tatweel (kashida / U+0640).
 *  4. Normalize superscript alif (ىٰ → ى, وٰ → ا, يٰ → يا, remaining ٰ → ا).
 *  5. Strip standard diacritics (harakat, sukun, shadda).
 *  6. Unify alif variants (أ إ آ ٱ → ا).
 *  7. Unify ya-maqsurah (ى → ي).
 *  8. Normalize ta-marbuta (ة → ه).
 *  9. Collapse whitespace.
 */
class QuranTextNormalizer
{
    // ── Unicode ranges ────────────────────────────────────────────────────────

    /** Quran-specific annotation code points: waqaf, sajdah, rub el-hizb … */
    private const QURAN_MARKS = "\x{06D6}-\x{06ED}";

    /** Arabic-Indic digits (٠–٩) */
    private const ARABIC_INDIC_DIGITS = "\x{0660}-\x{0669}";

    /** Extended Arabic-Indic digits (۰–۹) */
    private const EXTENDED_INDIC_DIGITS = "\x{06F0}-\x{06F9}";

    /** Arabic presentation forms that should be collapsed */
    private const ARABIC_PRESENTATION_FORMS = "\x{FB50}-\x{FDFF}\x{FE70}-\x{FEFF}";

    /** Standard harakat + shadda + sukun + elongation (U+064B–U+065F) */
    private const HARAKAT = "\x{064B}-\x{065F}";

    /** Superscript alif (U+0670) */
    private const SUPERSCRIPT_ALIF = "\x{0670}";

    /** Tatweel / kashida (U+0640) */
    private const TATWEEL = "\x{0640}";

    // ── Standalone waqaf annotation tokens ───────────────────────────────────

    /**
     * Standalone (non-adjacent-to-Arabic) annotation tokens that appear in
     * some Quran text sources as word-level stop signs.
     */
    private const ANNOTATION_TOKENS_PATTERN = 'قلى|صلى|قلي|[جمس]';

    // ── Public API ─────────────────────────────────────────────────────────

    /**
     * Remove all Quran-specific annotations from raw text.
     *
     * This strips waqaf/sajdah/rub-el-hizb code points, verse number digits,
     * and standalone annotation tokens (ج م لا قلى …) without touching the
     * Arabic letters of the actual recitation.
     */
    public function removeAnnotations(string $text): string
    {
        // 1. Replace mark code-points and digit ranges with spaces.
        $text = preg_replace(
            '/['.self::QURAN_MARKS.self::ARABIC_INDIC_DIGITS.self::EXTENDED_INDIC_DIGITS.'0-9]/u',
            ' ',
            $text,
        ) ?? $text;

        // 2. Remove standalone annotation tokens (only when not adjacent to Arabic letters).
        $text = preg_replace(
            '/(?<!\p{Arabic})(?:'.self::ANNOTATION_TOKENS_PATTERN.')(?!\p{Arabic})/u',
            ' ',
            $text,
        ) ?? $text;

        return $this->collapseSpaces($text);
    }

    /**
     * Tokenize text into recitation words.
     *
     * Applies annotation removal, then splits on whitespace, and drops any
     * remaining standalone annotation tokens.
     */
    public function tokenize(string $text): array
    {
        $normalized = $this->collapseSpaces($this->normalizeTajwid($text));

        if ($normalized === '') {
            return [];
        }

        $tokens = preg_split('/\s+/u', $normalized) ?: [];

        return array_values(array_filter(
            $tokens,
            fn (string $token): bool => $this->normalizeForComparison($token) !== ''
                && ! $this->isAnnotationToken($token),
        ));
    }

    /**
     * Normalize a single word for fuzzy comparison.
     *
     * Removes all diacritics, unifies letter variants, strips non-Arabic
     * characters. Used for equality checks (both sides normalized the same way).
     */
    public function normalizeForComparison(string $word): string
    {
        $word = $this->normalizeTajwid($word);
        $word = $this->normalizeDaggerAlifOrthography($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->removeDiacriticsAndMarks($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->unifyLetterVariants($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->stripPresentationForms($word);

        return preg_replace('/[^\p{Arabic}]/u', '', $word) ?? '';
    }

    /**
     * Extract core consonant skeleton for distance calculations.
     *
     * Same as normalizeForComparison but does NOT unify ة → ه or ى → ي,
     * preserving consonant distinctness for memorization checks.
     */
    public function coreLetters(string $word): string
    {
        $word = $this->normalizeTajwid($word);
        $word = $this->normalizeDaggerAlifOrthography($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->removeDiacriticsAndMarks($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->unifyAlifVariants($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);

        return preg_replace('/[^\p{Arabic}]/u', '', $word) ?? '';
    }

    /**
     * Bare letters: like coreLetters but also unifies أ إ → ا for
     * mandatory-mad pattern detection.
     */
    public function bareLetters(string $word): string
    {
        $word = $this->normalizeDaggerAlifOrthography($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = $this->stripDiacritics($word);
        $word = $this->normalizeKnownUthmaniOrthography($word);
        $word = str_replace(['ٱ', 'أ', 'إ'], ['ا', 'ا', 'ا'], $word);
        $word = $this->normalizeKnownUthmaniOrthography($word);

        return preg_replace('/[^\p{Arabic}]/u', '', $word) ?? '';
    }

    /**
     * Strip diacritics only (keep base Arabic letters including ة ى).
     * Used for hasHarakatDifference comparisons.
     */
    public function stripDiacritics(string $word): string
    {
        return preg_replace(
            '/['.self::HARAKAT.self::SUPERSCRIPT_ALIF.self::QURAN_MARKS.']/u',
            '',
            $this->stripNonArabic($word),
        ) ?? '';
    }

    /**
     * Remove non-Arabic characters except standard harakat (for hasHarakatDifference).
     */
    public function stripNonArabic(string $word): string
    {
        $word = $this->normalizeTajwid($word);

        return preg_replace('/[^\p{Arabic}\x{064B}-\x{065F}\x{0670}]/u', '', $word) ?? '';
    }

    /**
     * Split a Unicode string into individual grapheme clusters / code points.
     *
     * @return list<string>
     */
    public function characters(string $value): array
    {
        return preg_split('//u', $value, -1, PREG_SPLIT_NO_EMPTY) ?: [];
    }

    /**
     * Count Unicode code points (not bytes).
     */
    public function length(string $value): int
    {
        return count($this->characters($value));
    }

    /**
     * Return true if $token is a standalone Quran annotation token.
     *
     * NOTE: does NOT go through removeAnnotations() to avoid removing the very
     * token we are trying to identify. Strips only non-Arabic characters.
     */
    public function isAnnotationToken(string $token): bool
    {
        $arabicOnly = preg_replace('/[^\p{Arabic}]/u', '', $token) ?? '';

        return preg_match(
            '/^(?:'.self::ANNOTATION_TOKENS_PATTERN.')$/u',
            $arabicOnly,
        ) === 1;
    }

    // ── Private helpers ────────────────────────────────────────────────────

    private function removeDiacriticsAndMarks(string $word): string
    {
        return preg_replace(
            '/['.self::TATWEEL.self::HARAKAT.self::SUPERSCRIPT_ALIF.self::QURAN_MARKS.']/u',
            '',
            $word,
        ) ?? $word;
    }

    private function normalizeDaggerAlifOrthography(string $word): string
    {
        $word = preg_replace('/'.self::TATWEEL.'/u', '', $word) ?? $word;

        $word = preg_replace('/ى['.self::HARAKAT.']*'.self::SUPERSCRIPT_ALIF.'/u', 'ى', $word) ?? $word;
        $word = preg_replace('/و['.self::HARAKAT.']*'.self::SUPERSCRIPT_ALIF.'/u', 'ا', $word) ?? $word;
        $word = preg_replace('/ي['.self::HARAKAT.']*'.self::SUPERSCRIPT_ALIF.'/u', 'يا', $word) ?? $word;
        $word = preg_replace('/'.self::SUPERSCRIPT_ALIF.'/u', 'ا', $word) ?? $word;

        return $word;
    }

    private function normalizeKnownUthmaniOrthography(string $word): string
    {
        return str_replace(
            ['رحمان', 'الاه', 'ذالكم', 'ذالك', 'سماات'],
            ['رحمن', 'اله', 'ذلكم', 'ذلك', 'سماوات'],
            $word,
        );
    }

    /**
     * Unify all alif variants → ا, ya/maqsurah → ي, ta-marbuta → ه.
     */
    private function unifyLetterVariants(string $word): string
    {
        return str_replace(
            ['ٱ', 'أ', 'إ', 'آ', 'ى', 'ة'],
            ['ا', 'ا', 'ا', 'ا', 'ي', 'ه'],
            $word,
        );
    }

    /**
     * Unify alif variants only (keep ة, ى distinct for coreLetters).
     */
    private function unifyAlifVariants(string $word): string
    {
        return str_replace(
            ['ٱ', 'أ', 'إ', 'آ'],
            ['ا', 'ا', 'ا', 'ا'],
            $word,
        );
    }

    private function stripPresentationForms(string $word): string
    {
        return preg_replace('/['.self::ARABIC_PRESENTATION_FORMS.']/u', '', $word) ?? $word;
    }

    /**
     * Apply annotation removal and spacing normalization (used for tokenization).
     */
    private function normalizeTajwid(string $text): string
    {
        return $this->collapseSpaces($this->removeAnnotations($text));
    }

    private function collapseSpaces(string $text): string
    {
        return trim(preg_replace('/\s+/u', ' ', $text) ?? '');
    }
}
