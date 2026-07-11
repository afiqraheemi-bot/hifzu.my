<?php

namespace Tests\Unit;

use App\Modules\AI\Application\Services\QuranTextNormalizer;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class QuranTextNormalizerTest extends TestCase
{
    private QuranTextNormalizer $normalizer;

    protected function setUp(): void
    {
        parent::setUp();
        $this->normalizer = new QuranTextNormalizer;
    }

    // ── removeAnnotations ──────────────────────────────────────────────────

    public function test_removes_waqaf_jaa_iz_mark(): void
    {
        // ج (U+062C when standalone) used as "Waqaf Jaa-iz" annotation
        $result = $this->normalizer->removeAnnotations('فَسَبِّحْ بِحَمْدِ رَبِّكَ ج وَاسْتَغْفِرْهُ');
        $this->assertSame('فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ', $result);
    }

    public function test_removes_meem_waqaf_annotation(): void
    {
        $result = $this->normalizer->removeAnnotations('الله م الرحمن');
        $this->assertSame('الله الرحمن', $result);
    }

    public function test_removes_qaly_stop_sign(): void
    {
        $result = $this->normalizer->removeAnnotations('الله قلى أحد');
        $this->assertSame('الله أحد', $result);
    }

    public function test_removes_saly_stop_sign(): void
    {
        $result = $this->normalizer->removeAnnotations('الله صلى الصمد');
        $this->assertSame('الله الصمد', $result);
    }

    public function test_preserves_laa_negation_particle_in_remove_annotations(): void
    {
        // لا is the Arabic negation particle — it must NEVER be stripped.
        // The Quran waqaf "laa" annotation is U+06D9, already handled by QURAN_MARKS.
        $result = $this->normalizer->removeAnnotations('لا تَأْخُذُهُ سِنَةٌ');
        $this->assertStringContainsString('لا', $result);

        $result2 = $this->normalizer->removeAnnotations('قُلْ لا أَعْبُدُ');
        $this->assertStringContainsString('لا', $result2);
    }

    public function test_removes_uthmani_quran_marks(): void
    {
        // U+06D6 (ۖ) through U+06ED
        $input = 'قُلْ ۖ هُوَ ۗ اللَّهُ ۛ أَحَدٌ';
        $result = $this->normalizer->removeAnnotations($input);
        $this->assertSame('قُلْ هُوَ اللَّهُ أَحَدٌ', $result);
    }

    public function test_removes_arabic_indic_verse_numbers(): void
    {
        $input = 'قُلْ هُوَ اللَّهُ أَحَدٌ ١';
        $result = $this->normalizer->removeAnnotations($input);
        $this->assertSame('قُلْ هُوَ اللَّهُ أَحَدٌ', $result);
    }

    public function test_removes_western_digits(): void
    {
        $input = 'قُلْ هُوَ اللَّهُ أَحَدٌ 1';
        $result = $this->normalizer->removeAnnotations($input);
        $this->assertSame('قُلْ هُوَ اللَّهُ أَحَدٌ', $result);
    }

    public function test_does_not_remove_arabic_letters_from_words(): void
    {
        // 'ج' inside a word like جاء should NOT be removed
        $result = $this->normalizer->removeAnnotations('إِذَا جَاءَ نَصْرُ اللَّهِ');
        $this->assertSame('إِذَا جَاءَ نَصْرُ اللَّهِ', $result);
    }

    public function test_multiple_annotations_in_sequence_collapsed(): void
    {
        // م and ج are stripped as single-letter waqaf annotation tokens.
        // لا is a real Arabic word and is now preserved.
        $input = 'اللَّهُ م ج لا الصَّمَدُ';
        $result = $this->normalizer->removeAnnotations($input);
        $this->assertSame('اللَّهُ لا الصَّمَدُ', $result);
    }

    // ── tokenize ───────────────────────────────────────────────────────────

    public function test_tokenize_basic_arabic(): void
    {
        $tokens = $this->normalizer->tokenize('قل هو الله أحد');
        $this->assertSame(['قل', 'هو', 'الله', 'أحد'], $tokens);
    }

    public function test_tokenize_strips_harakat(): void
    {
        // Words with full diacritics should tokenize to their base forms
        // (tokenize keeps diacritics on the tokens, normalization strips for comparison)
        $tokens = $this->normalizer->tokenize('قُلْ هُوَ اللَّهُ أَحَدٌ');
        $this->assertCount(4, $tokens);
    }

    public function test_tokenize_drops_waqaf_token(): void
    {
        $tokens = $this->normalizer->tokenize('فَسَبِّحْ بِحَمْدِ رَبِّكَ ج وَاسْتَغْفِرْهُ');
        $this->assertNotContains('ج', $tokens);
        $this->assertCount(4, $tokens);
    }

    public function test_tokenize_drops_verse_numbers(): void
    {
        $tokens = $this->normalizer->tokenize('قل هو الله أحد ١ الله الصمد ٢');
        $this->assertNotContains('١', $tokens);
        $this->assertNotContains('٢', $tokens);
        $this->assertCount(6, $tokens);
    }

    public function test_tokenize_empty_string_returns_empty(): void
    {
        $this->assertSame([], $this->normalizer->tokenize(''));
        $this->assertSame([], $this->normalizer->tokenize('   '));
    }

    public function test_tokenize_annotation_only_string_returns_empty(): void
    {
        // A string that is nothing but waqaf markers should produce no tokens.
        $this->assertSame([], $this->normalizer->tokenize('ج م'));
    }

    public function test_tokenize_laa_annotation_only_produces_laa_token(): void
    {
        // لا is a lexical token and must survive tokenization.
        $tokens = $this->normalizer->tokenize('لا');
        $this->assertSame(['لا'], $tokens);
    }

    // ── normalizeForComparison ─────────────────────────────────────────────

    public function test_normalize_strips_all_harakat(): void
    {
        $this->assertSame('قل', $this->normalizer->normalizeForComparison('قُلْ'));
        $this->assertSame('الله', $this->normalizer->normalizeForComparison('اللَّهُ'));
    }

    public function test_normalize_unifies_alif_variants(): void
    {
        $this->assertSame('اذا', $this->normalizer->normalizeForComparison('إِذَا'));
        $this->assertSame('الله', $this->normalizer->normalizeForComparison('ٱللَّهُ'));
    }

    public function test_normalize_unifies_ya_maqsurah(): void
    {
        // ى → ي
        $this->assertSame('في', $this->normalizer->normalizeForComparison('فِى'));
    }

    public function test_normalize_unifies_ta_marbuta(): void
    {
        // ة → ه
        $this->assertSame('سنه', $this->normalizer->normalizeForComparison('سِنَةٌ'));
    }

    public function test_normalize_removes_tatweel(): void
    {
        $this->assertSame('الله', $this->normalizer->normalizeForComparison('اللـّه'));
    }

    public function test_normalize_matches_contextual_dagger_alif_on_maqsurah_and_lexical_waw(): void
    {
        $this->assertSame(
            $this->normalizer->normalizeForComparison('على'),
            $this->normalizer->normalizeForComparison('عَلَىٰ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('ترى'),
            $this->normalizer->normalizeForComparison('تَرَىٰ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('والحياة'),
            $this->normalizer->normalizeForComparison('وَٱلْحَيَوٰةَ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('الصلاة'),
            $this->normalizer->normalizeForComparison('ٱلصَّلَوٰةَ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('الزكاة'),
            $this->normalizer->normalizeForComparison('ٱلزَّكَوٰةَ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('ازواج'),
            $this->normalizer->normalizeForComparison('أَزْوَٰجٌ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('اموالهم'),
            $this->normalizer->normalizeForComparison('أَمْوَٰلَهُمْ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('ابواب'),
            $this->normalizer->normalizeForComparison('أَبْوَٰبٍ'),
        );
        $this->assertSame(
            $this->normalizer->normalizeForComparison('واحدة'),
            $this->normalizer->normalizeForComparison('وَٰحِدَةًۭ'),
        );
        $this->assertNotSame(
            $this->normalizer->normalizeForComparison('ازاج'),
            $this->normalizer->normalizeForComparison('أَزْوَٰجٌ'),
        );
    }

    public function test_shared_recitation_corpus_normalization_pairs_match(): void
    {
        $corpus = json_decode(
            file_get_contents(dirname(__DIR__).'/Fixtures/recitation_corpus.json'),
            true,
            flags: JSON_THROW_ON_ERROR,
        );

        foreach ($corpus['normalization_pairs'] as $pair) {
            $this->assertSame(
                $this->normalizer->normalizeForComparison($pair['expected']),
                $this->normalizer->normalizeForComparison($pair['spoken']),
                $pair['label'],
            );
        }
    }

    // ── coreLetters ────────────────────────────────────────────────────────

    public function test_core_letters_keeps_ya_and_ta_marbuta_distinct(): void
    {
        // ى and ة should NOT be unified in coreLetters
        $core = $this->normalizer->coreLetters('فِى');
        $this->assertStringContainsString('ى', $core);
    }

    public function test_core_letters_strips_harakat(): void
    {
        $this->assertSame('قل', $this->normalizer->coreLetters('قُلْ'));
    }

    // ── bareLetters ────────────────────────────────────────────────────────

    public function test_bare_letters_unifies_hamzah_alif(): void
    {
        $this->assertSame('اذا', $this->normalizer->bareLetters('إذا'));
        $this->assertSame('اذا', $this->normalizer->bareLetters('إِذَا'));
    }

    public function test_bare_letters_strips_diacritics(): void
    {
        $this->assertSame('جاءنصرالله', $this->normalizer->bareLetters('جَاءَ نَصْرُ اللَّهِ'));
    }

    // ── stripDiacritics & stripNonArabic ──────────────────────────────────

    public function test_strip_diacritics_keeps_base_letters(): void
    {
        $result = $this->normalizer->stripDiacritics('يَدْخُلُونَ');
        $this->assertSame('يدخلون', $result);
    }

    public function test_strip_non_arabic_keeps_harakat(): void
    {
        $result = $this->normalizer->stripNonArabic('يَدْخُلُونَ');
        $this->assertStringContainsString('يَ', $result);
    }

    public function test_strip_diacritics_removes_sukun(): void
    {
        // Sukun is U+0652, within 064B-065F
        $result = $this->normalizer->stripDiacritics('يَدْخُلُوْنَ');
        $this->assertSame('يدخلون', $result);
    }

    // ── characters & length ───────────────────────────────────────────────

    public function test_characters_splits_arabic_correctly(): void
    {
        $chars = $this->normalizer->characters('قل');
        $this->assertSame(['ق', 'ل'], $chars);
    }

    public function test_length_counts_code_points_not_bytes(): void
    {
        // Each Arabic letter is multiple bytes but one code point
        $this->assertSame(2, $this->normalizer->length('قل'));
        $this->assertSame(4, $this->normalizer->length('الله'));
    }

    // ── isAnnotationToken ─────────────────────────────────────────────────

    public function test_annotation_tokens_recognised(): void
    {
        $this->assertTrue($this->normalizer->isAnnotationToken('ج'));
        $this->assertTrue($this->normalizer->isAnnotationToken('م'));
        $this->assertTrue($this->normalizer->isAnnotationToken('قلى'));
        $this->assertTrue($this->normalizer->isAnnotationToken('صلى'));
    }

    public function test_laa_is_not_an_annotation_token(): void
    {
        // لا is the Arabic negation particle, not a waqaf annotation.
        // The actual Quran waqaf "laa" sign is U+06D9, handled by QURAN_MARKS.
        $this->assertFalse($this->normalizer->isAnnotationToken('لا'));
    }

    public function test_normal_words_not_annotation_tokens(): void
    {
        $this->assertFalse($this->normalizer->isAnnotationToken('الله'));
        $this->assertFalse($this->normalizer->isAnnotationToken('جاء'));
        $this->assertFalse($this->normalizer->isAnnotationToken('قل'));
    }

    // ── لا preservation regression tests ──────────────────────────────────

    #[DataProvider('laaPreservationProvider')]
    public function test_laa_negation_particle_preserved_end_to_end(string $phrase, string $expectedNormalized): void
    {
        // The full tokenize → normalizeForComparison pipeline must preserve لا.
        // removeAnnotations() is NOT checked directly: diacriticized لَا would fail
        // a byte-exact assertStringContains for bare لا even when correct.
        $tokens = $this->normalizer->tokenize($phrase);
        $this->assertNotEmpty($tokens, "tokenize() produced empty result for '$phrase'");

        $normalizedTokens = array_map([$this->normalizer, 'normalizeForComparison'], $tokens);
        $this->assertContains(
            $expectedNormalized,
            $normalizedTokens,
            "tokenize() dropped '$expectedNormalized' from '$phrase'; got: ".implode(', ', $normalizedTokens),
        );
    }

    #[DataProvider('laaPreservationProvider')]
    public function test_laa_normalize_for_comparison_returns_nonempty(string $phrase, string $expectedNormalized): void
    {
        // normalizeForComparison on the bare token must also return non-empty.
        $this->assertNotEmpty(
            $this->normalizer->normalizeForComparison($expectedNormalized),
            "normalizeForComparison('$expectedNormalized') returned empty string",
        );
    }

    public static function laaPreservationProvider(): array
    {
        return [
            // Al-Kafirun 109:2 — the original production bug
            'لا أعبد' => ['لا أعبد', 'لا'],
            // General negation
            'لا أخاف' => ['لا أخاف', 'لا'],
            // Al-Qiyamah 75:1 (with full diacritics — laa must survive harakat strip)
            'لا أقسم' => ['لَا أُقْسِمُ بِيَوْمِ الْقِيَامَةِ', 'لا'],
            // Shahada form (both standalone لا and embedded إلا must survive)
            'لا إله إلا الله' => ['لَا إِلَٰهَ إِلَّا اللَّهُ', 'لا'],
            // Al-Fatihah 1:7 — waw+laa is a single merged token, must survive as ولا
            'ولا الضالين' => ['وَلَا الضَّالِّينَ', 'ولا'],
        ];
    }
}
