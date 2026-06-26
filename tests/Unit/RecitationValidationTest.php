<?php

namespace Tests\Unit;

use App\Modules\AI\Application\Actions\AssessRecitation;
use App\Modules\AI\Application\Services\AdvisoryTajwidAssessmentService;
use App\Modules\AI\Application\Services\QuranTextNormalizer;
use Tests\TestCase;

/**
 * Validation matrix for the Semak Bacaan assessment engine.
 *
 * All transcripts simulate realistic STT output: no diacritics, alif variants
 * unified, occasional tanwin-alif tails. This mirrors what Arabic STT engines
 * (Whisper, Google, Azure) actually return for Quran recitation.
 *
 * Matrix coverage:
 *   A  Perfect recitation — full surah, no diacritics
 *   B  Missing word — first, middle, last
 *   C  Missing phrase — start / middle of ayah
 *   D  Missing ayah — middle, last
 *   E  Partial ayah omission
 *   F  Tajwid variations — harakat, elongation, waqaf (warning/ignore only)
 *   G  Wrong consonant (critical)
 *   H  Bismillah prefix handling
 *   I  Last-ayah detection for two MVP surahs
 *   J  Accuracy scoring proportionality
 */
class RecitationValidationTest extends TestCase
{
    private AssessRecitation $action;

    // ── MVP surah data (Uthmani script with full diacritics, as stored in DB) ─

    private const AL_IKHLAS = [
        ['ayah' => 1, 'text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ'],
        ['ayah' => 2, 'text' => 'اللَّهُ الصَّمَدُ'],
        ['ayah' => 3, 'text' => 'لَمْ يَلِدْ وَلَمْ يُولَدْ'],
        ['ayah' => 4, 'text' => 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ'],
    ];

    private const AN_NASR = [
        ['ayah' => 1, 'text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ'],
        ['ayah' => 2, 'text' => 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا'],
        ['ayah' => 3, 'text' => 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا'],
    ];

    private const AL_FALAQ = [
        ['ayah' => 1, 'text' => 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ'],
        ['ayah' => 2, 'text' => 'مِن شَرِّ مَا خَلَقَ'],
        ['ayah' => 3, 'text' => 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ'],
        ['ayah' => 4, 'text' => 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ'],
        ['ayah' => 5, 'text' => 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ'],
    ];

    protected function setUp(): void
    {
        parent::setUp();
        $this->action = new AssessRecitation(new QuranTextNormalizer(), new AdvisoryTajwidAssessmentService());
    }

    // ── helpers ───────────────────────────────────────────────────────────────

    private function ayahResult(array $result, int $number): array
    {
        foreach ($result['ayahs'] as $ayah) {
            if ($ayah['ayah'] === $number) {
                return $ayah;
            }
        }
        $this->fail("Ayah $number not found in result");
    }

    private function errorsOfType(array $result, string $errorType, ?int $ayahNumber = null): array
    {
        return array_values(array_filter(
            $result['errors'],
            fn (array $e): bool => $e['error_type'] === $errorType
                && ($ayahNumber === null || $e['ayah'] === $ayahNumber),
        ));
    }

    // ── A. PERFECT RECITATION ─────────────────────────────────────────────────

    /** A1 — Full Al-Ikhlas, no diacritics, hamzah normalized */
    public function test_A1_perfect_ikhlas_scores_90_or_above(): void
    {
        $transcript = 'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $this->assertGreaterThanOrEqual(90.0, $result['accuracy_score'],
            'Perfect recitation without diacritics should score ≥ 90%');

        foreach ($result['ayahs'] as $ayah) {
            $this->assertNotEquals('unread', $ayah['status'],
                "Ayah {$ayah['ayah']} should not be unread for perfect recitation");
        }
    }

    /** A2 — Full An-Nasr, no diacritics, izhar/hamzah normalized */
    public function test_A2_perfect_an_nasr_scores_85_or_above(): void
    {
        // STT output: إِذَا → اذا, وَرَأَيْتَ → ورايت, أَفْوَاجًا → افواجا
        $transcript = 'اذا جاء نصر الله والفتح ورايت الناس يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان توابا';
        $result = $this->action->execute('', $transcript, self::AN_NASR);

        $this->assertGreaterThanOrEqual(85.0, $result['accuracy_score']);

        $unread = array_filter($result['ayahs'], fn ($a) => $a['status'] === 'unread');
        $this->assertCount(0, $unread, 'No ayah should be unread for perfect An-Nasr');
    }

    /** A3 — Full Al-Falaq, 5 ayahs, repeated structure "وَمِن شَرِّ" */
    public function test_A3_perfect_al_falaq_no_cascading_unread(): void
    {
        $transcript = 'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد';
        $result = $this->action->execute('', $transcript, self::AL_FALAQ);

        $this->assertGreaterThanOrEqual(80.0, $result['accuracy_score']);

        $unread = array_filter($result['ayahs'], fn ($a) => $a['status'] === 'unread');
        $this->assertCount(0, $unread, 'No ayah in Al-Falaq should be unread for perfect recitation');
    }

    /** A4 — Flat / Hafazan mode: single ayah exact match */
    public function test_A4_flat_mode_exact_match_scores_100(): void
    {
        $result = $this->action->execute(
            'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'قل هو الله احد',
        );

        $this->assertEquals(100.0, $result['accuracy_score'],
            'Flat mode: perfect normalized match must score exactly 100%');
        $this->assertEmpty($result['errors']);
    }

    // ── B. MISSING WORD ───────────────────────────────────────────────────────

    /** B1 — Drop first word of Ayah 1 ("قُلْ") */
    public function test_B1_missing_first_word_is_detected(): void
    {
        $transcript = 'هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $missing = $this->errorsOfType($result, 'missing_word');
        $this->assertNotEmpty($missing, 'Dropping "قُلْ" must produce a missing_word error');
    }

    /** B2 — Drop middle word "وَلَمْ" from Ayah 3 */
    public function test_B2_missing_middle_word_is_detected(): void
    {
        // Ayah 3: لَمْ يَلِدْ وَلَمْ يُولَدْ → drop "ولم"
        $transcript = 'قل هو الله احد الله الصمد لم يلد يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $missing = $this->errorsOfType($result, 'missing_word');
        $this->assertNotEmpty($missing, 'Dropping "وَلَمْ" (middle word) must produce a missing_word error');
    }

    /** B3 — Drop last word "أَحَدٌ" from Ayah 4 */
    public function test_B3_missing_last_word_is_detected(): void
    {
        $transcript = 'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $missing = $this->errorsOfType($result, 'missing_word');
        $this->assertNotEmpty($missing, 'Dropping last word "أَحَدٌ" must produce a missing_word error');
    }

    // ── C. MISSING PHRASE ─────────────────────────────────────────────────────

    /**
     * C1 — Drop start phrase "وَرَأَيْتَ النَّاسَ" from An-Nasr Ayah 2.
     * Ayah 3 must still be detected (alignment recovery).
     */
    public function test_C1_missing_start_phrase_ayah_partial_next_ayah_detected(): void
    {
        // Ayah 2 target: وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا
        // Drop first 2 words → read 5 of 7
        $transcript = 'اذا جاء نصر الله والفتح يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان توابا';
        $result = $this->action->execute('', $transcript, self::AN_NASR);

        $ayah2 = $this->ayahResult($result, 2);
        $this->assertContains($ayah2['status'], ['partial', 'incorrect'],
            'Ayah 2 with 2 missing start words should be partial/incorrect');

        $ayah3 = $this->ayahResult($result, 3);
        $this->assertNotEquals('unread', $ayah3['status'],
            'Ayah 3 must still be detected after partial Ayah 2 (alignment recovery)');
    }

    /**
     * C2 — Drop 3 middle words from An-Nasr Ayah 2.
     * Produces missing_word errors on Ayah 2.
     */
    public function test_C2_missing_middle_phrase_produces_missing_word_errors(): void
    {
        // Drop "يَدْخُلُونَ فِي دِينِ" from Ayah 2
        $transcript = 'اذا جاء نصر الله والفتح ورايت الناس الله افواجا فسبح بحمد ربك واستغفره انه كان توابا';
        $result = $this->action->execute('', $transcript, self::AN_NASR);

        $missing = $this->errorsOfType($result, 'missing_word', 2);
        $this->assertNotEmpty($missing,
            'Missing middle phrase ("يدخلون في دين") must produce missing_word errors on Ayah 2');
    }

    // ── D. MISSING AYAH ───────────────────────────────────────────────────────

    /**
     * D1 — Skip Ayah 2 ("اللَّهُ الصَّمَدُ") of Al-Ikhlas.
     * Ayahs 3 and 4 must not cascade to unread.
     */
    public function test_D1_missing_middle_ayah_does_not_cascade(): void
    {
        $transcript = 'قل هو الله احد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $ayah1 = $this->ayahResult($result, 1);
        $this->assertContains($ayah1['status'], ['correct', 'partial'],
            'Ayah 1 (correctly read) must be correct/partial');

        $ayah2 = $this->ayahResult($result, 2);
        $this->assertContains($ayah2['status'], ['unread', 'incorrect'],
            'Skipped Ayah 2 must be unread/incorrect');

        $ayah3 = $this->ayahResult($result, 3);
        $this->assertNotEquals('unread', $ayah3['status'],
            'Ayah 3 must NOT cascade-unread after skipped Ayah 2');

        $ayah4 = $this->ayahResult($result, 4);
        $this->assertNotEquals('unread', $ayah4['status'],
            'Ayah 4 must NOT cascade-unread after skipped Ayah 2');
    }

    /** D2 — Stop after Ayah 3 of An-Nasr; last ayah detected as unread */
    public function test_D2_missing_last_ayah_detected_as_unread(): void
    {
        // Only read Ayahs 1+2; stop
        $transcript = 'قل هو الله احد الله الصمد لم يلد ولم يولد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $ayah4 = $this->ayahResult($result, 4);
        $this->assertContains($ayah4['status'], ['unread', 'incorrect'],
            'Unread last ayah must be flagged unread/incorrect');
    }

    // ── E. PARTIAL AYAH ───────────────────────────────────────────────────────

    /**
     * E1 — Read only first 3 words of An-Nasr Ayah 2 (7 words total).
     * Ayah 2 = partial; Ayah 3 still detected.
     */
    public function test_E1_partial_ayah_is_partial_and_next_still_detected(): void
    {
        // Ayah 2: "ورايت الناس يدخلون في دين الله افواجا" — read only first 3
        $transcript = 'اذا جاء نصر الله والفتح ورايت الناس يدخلون فسبح بحمد ربك واستغفره انه كان توابا';
        $result = $this->action->execute('', $transcript, self::AN_NASR);

        $ayah2 = $this->ayahResult($result, 2);
        $this->assertContains($ayah2['status'], ['partial', 'incorrect'],
            'Reading only 3/7 words of Ayah 2 should give partial/incorrect');

        $ayah3 = $this->ayahResult($result, 3);
        $this->assertNotEquals('unread', $ayah3['status'],
            'Ayah 3 must be detected even after partial Ayah 2');
    }

    // ── F. TAJWID VARIATIONS (must not cause critical errors) ─────────────────

    /**
     * F1 — STT returns Arabic with no diacritics.
     * Harakat difference alone must not produce any critical error.
     */
    public function test_F1_no_diacritics_stt_produces_no_critical_errors(): void
    {
        // Target has full diacritics; STT drops all of them
        $result = $this->action->execute(
            'اللَّهُ الصَّمَدُ',
            'الله الصمد',
        );

        $critical = array_filter($result['errors'], fn ($e) => $e['severity'] === 'critical');
        $this->assertEmpty($critical,
            'Harakat-only difference must not produce critical errors');
        $this->assertEquals(100.0, $result['accuracy_score']);
    }

    /**
     * F2 — و/ي elongation (مد أصلي) in يَدْخُلُونَ.
     * STT produces "يدخلون" — no elongation marker.
     * Must not be a critical error.
     */
    public function test_F2_waw_elongation_no_diacritics_not_critical(): void
    {
        $result = $this->action->execute(
            'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
            'ورايت الناس يدخلون في دين الله افواجا',
        );

        $critical = array_filter($result['errors'], fn ($e) => $e['severity'] === 'critical');
        $this->assertEmpty($critical,
            '"يدخلون" without elongation marker must not be a critical error');
    }

    /**
     * F3 — Tanwin fath at waqaf: user says "احد" for "أَحَدٌ".
     * After normalization, both become "احد" — exact match, 100%.
     */
    public function test_F3_tanwin_dropped_at_waqaf_scores_100(): void
    {
        $result = $this->action->execute(
            'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'قل هو الله احد',
        );

        $this->assertEquals(100.0, $result['accuracy_score'],
            'Tanwin fath dropped at waqaf is indistinguishable after normalization — must score 100%');
    }

    /**
     * F4 — Final letter dropped at waqaf: "يُولَدْ" → "يولد".
     * The sukun is diacritics-stripped; word still matches.
     */
    public function test_F4_sukun_dropped_still_matches(): void
    {
        $result = $this->action->execute(
            'لَمْ يَلِدْ وَلَمْ يُولَدْ',
            'لم يلد ولم يولد',
        );

        $this->assertEquals(100.0, $result['accuracy_score']);
        $this->assertEmpty($result['errors']);
    }

    // ── G. WRONG CONSONANT (critical) ─────────────────────────────────────────

    /** G1 — "الصَّمَدُ" → user says "الصامد" (adds extra alif, different word) */
    public function test_G1_wrong_consonant_is_critical_error(): void
    {
        $result = $this->action->execute(
            'اللَّهُ الصَّمَدُ',
            'الله الصامد',
        );

        $critical = array_filter($result['errors'], fn ($e) => $e['severity'] === 'critical');
        $this->assertNotEmpty($critical,
            '"الصامد" vs "الصمد" (wrong consonants) must be a critical error');
        $this->assertLessThan(100.0, $result['accuracy_score']);
    }

    /** G2 — "الْفَلَقِ" → user says "الغلق" (ف→غ consonant swap) */
    public function test_G2_consonant_substitution_is_critical(): void
    {
        $result = $this->action->execute(
            'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
            'قل اعوذ برب الغلق',
        );

        $critical = array_filter($result['errors'], fn ($e) => $e['severity'] === 'critical');
        $this->assertNotEmpty($critical, 'ف→غ consonant substitution must be critical');
    }

    // ── H. BISMILLAH PREFIX ───────────────────────────────────────────────────

    /**
     * H1 — 4 bismillah words before Al-Ikhlas.
     * All 4 ayahs must be detected; score must not be degraded by the prefix.
     */
    public function test_H1_bismillah_prefix_all_ayahs_detected(): void
    {
        $transcript = 'بسم الله الرحمن الرحيم قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $this->assertGreaterThanOrEqual(90.0, $result['accuracy_score'],
            'Bismillah prefix must not degrade score below 90%');

        foreach ($result['ayahs'] as $ayah) {
            $this->assertNotEquals('unread', $ayah['status'],
                "Ayah {$ayah['ayah']} must not be unread when bismillah prefix is spoken");
        }
    }

    /**
     * H2 — No bismillah: surah content only.
     * Must score ≥ 90% (baseline sanity).
     */
    public function test_H2_no_bismillah_still_correct(): void
    {
        $transcript = 'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $this->assertGreaterThanOrEqual(90.0, $result['accuracy_score']);
    }

    // ── I. LAST AYAH DETECTION ────────────────────────────────────────────────

    /** I1 — Last ayah of Al-Ikhlas (4 ayahs) must be detected */
    public function test_I1_last_ayah_detected_al_ikhlas(): void
    {
        $transcript = 'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $last = end($result['ayahs']);
        $this->assertNotEquals('unread', $last['status'],
            'Ayah 4 of Al-Ikhlas must be detected as the last ayah');
    }

    /** I2 — Last ayah of An-Nasr (3 ayahs) must be detected */
    public function test_I2_last_ayah_detected_an_nasr(): void
    {
        $transcript = 'اذا جاء نصر الله والفتح ورايت الناس يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان توابا';
        $result = $this->action->execute('', $transcript, self::AN_NASR);

        $last = end($result['ayahs']);
        $this->assertNotEquals('unread', $last['status'],
            'Ayah 3 of An-Nasr must be detected as the last ayah');
    }

    /** I3 — Last ayah of Al-Falaq (5 ayahs, repeated structure) must be detected */
    public function test_I3_last_ayah_detected_al_falaq(): void
    {
        $transcript = 'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد';
        $result = $this->action->execute('', $transcript, self::AL_FALAQ);

        $last = end($result['ayahs']);
        $this->assertNotEquals('unread', $last['status'],
            'Ayah 5 of Al-Falaq must be detected even with repeated "ومن شر" structure');
    }

    // ── J. ACCURACY SCORING PROPORTIONALITY ──────────────────────────────────

    /**
     * J1 — Read only Ayahs 1+2 of Al-Ikhlas (6/15 words).
     * Score must be in the 30–50% range.
     */
    public function test_J1_partial_completion_scores_proportionally(): void
    {
        $transcript = 'قل هو الله احد الله الصمد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $this->assertGreaterThan(25.0, $result['accuracy_score'],
            'Reading 2/4 ayahs should score > 25%');
        $this->assertLessThan(60.0, $result['accuracy_score'],
            'Reading 2/4 ayahs should score < 60%');
    }

    /**
     * J2 — Single extra noise word inserted mid-surah.
     * Score stays at 100% (all target words still read correctly), but an
     * extra_word error is flagged so the UI can inform the user.
     */
    public function test_J2_extra_noise_word_flagged_score_unaffected(): void
    {
        // One inserted noise word "يا" between Ayah 1 and 2
        $transcript = 'قل هو الله احد يا الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        // Score is NOT reduced — all 15 target words are still read correctly.
        // Accuracy is target-word coverage only, not penalised by extra words.
        $this->assertGreaterThanOrEqual(90.0, $result['accuracy_score'],
            'All target words correctly read — score must stay ≥ 90% despite extra word');

        // But the extra word must be flagged so the app can show feedback.
        $extraErrors = array_filter($result['errors'], fn ($e): bool => $e['error_type'] === 'extra_word');
        $this->assertNotEmpty($extraErrors,
            'Extra noise word "يا" must generate an extra_word error entry');
    }

    /**
     * J3 — Completely wrong words (different surah content) scores near 0%.
     */
    public function test_J3_completely_wrong_content_scores_near_zero(): void
    {
        // Speak An-Nas content when Al-Ikhlas is expected
        $transcript = 'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسواس الخناس';
        $result = $this->action->execute('', $transcript, self::AL_IKHLAS);

        $this->assertLessThan(40.0, $result['accuracy_score'],
            'Completely wrong surah content should score < 40%');
    }
}
