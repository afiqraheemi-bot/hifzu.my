<?php

namespace Tests\Unit;

use App\Modules\AI\Application\Actions\AssessRecitation;
use App\Modules\AI\Application\Services\AdvisoryTajwidAssessmentService;
use App\Modules\AI\Application\Services\QuranTextNormalizer;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\Attributes\Group;
use Tests\TestCase;

#[Group('production-validation')]
class RecitationProductionValidationTest extends TestCase
{
    private AssessRecitation $engine;
    private static array $report = [];

    // ── Surah data (Uthmani script with full diacritics) ──────────────────

    private const AL_FATIHAH = [
        ['ayah' => 1, 'text' => 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'],
        ['ayah' => 2, 'text' => 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'],
        ['ayah' => 3, 'text' => 'الرَّحْمَٰنِ الرَّحِيمِ'],
        ['ayah' => 4, 'text' => 'مَالِكِ يَوْمِ الدِّينِ'],
        ['ayah' => 5, 'text' => 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ'],
        ['ayah' => 6, 'text' => 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ'],
        ['ayah' => 7, 'text' => 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرَ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ'],
    ];

    private const AL_IKHLAS = [
        ['ayah' => 1, 'text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ'],
        ['ayah' => 2, 'text' => 'اللَّهُ الصَّمَدُ'],
        ['ayah' => 3, 'text' => 'لَمْ يَلِدْ وَلَمْ يُولَدْ'],
        ['ayah' => 4, 'text' => 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ'],
    ];

    private const AL_FALAQ = [
        ['ayah' => 1, 'text' => 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ'],
        ['ayah' => 2, 'text' => 'مِن شَرِّ مَا خَلَقَ'],
        ['ayah' => 3, 'text' => 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ'],
        ['ayah' => 4, 'text' => 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ'],
        ['ayah' => 5, 'text' => 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ'],
    ];

    private const AN_NAS = [
        ['ayah' => 1, 'text' => 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ'],
        ['ayah' => 2, 'text' => 'مَلِكِ النَّاسِ'],
        ['ayah' => 3, 'text' => 'إِلَٰهِ النَّاسِ'],
        ['ayah' => 4, 'text' => 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ'],
        ['ayah' => 5, 'text' => 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ'],
        ['ayah' => 6, 'text' => 'مِنَ الْجِنَّةِ وَالنَّاسِ'],
    ];

    private const AL_ASR = [
        ['ayah' => 1, 'text' => 'وَالْعَصْرِ'],
        ['ayah' => 2, 'text' => 'إِنَّ الْإِنسَانَ لَفِي خُسْرٍ'],
        ['ayah' => 3, 'text' => 'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ'],
    ];

    private const AL_KAFIRUN = [
        ['ayah' => 1, 'text' => 'قُلْ يَا أَيُّهَا الْكَافِرُونَ'],
        ['ayah' => 2, 'text' => 'لَا أَعْبُدُ مَا تَعْبُدُونَ'],
        ['ayah' => 3, 'text' => 'وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ'],
        ['ayah' => 4, 'text' => 'وَلَا أَنَا عَابِدٌ مَّا عَبَدتُّمْ'],
        ['ayah' => 5, 'text' => 'وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ'],
        ['ayah' => 6, 'text' => 'لَكُمْ دِينُكُمْ وَلِيَ دِينِ'],
    ];

    protected function setUp(): void
    {
        parent::setUp();
        $this->engine = new AssessRecitation(
            new QuranTextNormalizer(),
            new AdvisoryTajwidAssessmentService(),
        );
    }

    public static function tearDownAfterClass(): void
    {
        parent::tearDownAfterClass();

        usort(self::$report, fn ($a, $b) => [$a['surah'], $a['scenario']] <=> [$b['surah'], $b['scenario']]);

        $total  = count(self::$report);
        $passed = count(array_filter(self::$report, fn ($r) => $r['result'] === 'PASS'));

        $w = [16, 34, 8, 7, 6];
        $sep = '+-' . implode('-+-', array_map(fn ($n) => str_repeat('-', $n), $w)) . '-+';

        $lines   = [];
        $lines[] = '';
        $lines[] = $sep;
        $lines[] = '|  RECITATION ENGINE — PRODUCTION VALIDATION REPORT' . str_repeat(' ', 30) . '|';
        $lines[] = $sep;
        $lines[] = '| ' . str_pad('Surah',    $w[0]) . ' | '
                        . str_pad('Scenario', $w[1]) . ' | '
                        . str_pad('Score',    $w[2]) . ' | '
                        . str_pad('Errors',   $w[3]) . ' | '
                        . str_pad('Result',   $w[4]) . ' |';
        $lines[] = $sep;

        $lastSurah = '';
        foreach (self::$report as $row) {
            if ($row['surah'] !== $lastSurah && $lastSurah !== '') {
                $lines[] = $sep;
            }
            $lastSurah = $row['surah'];

            $score  = $row['result'] === 'SKIP' ? '    N/A ' : str_pad(number_format($row['score'], 1) . '%', $w[2], ' ', STR_PAD_LEFT);
            $errors = $row['result'] === 'SKIP' ? '    N/A' : str_pad((string) $row['errors'], $w[3], ' ', STR_PAD_LEFT);

            $lines[] = '| ' . str_pad($row['surah'],    $w[0]) . ' | '
                            . str_pad($row['scenario'], $w[1]) . ' | '
                            . $score                            . ' | '
                            . $errors                          . ' | '
                            . str_pad($row['result'],   $w[4]) . ' |';
        }

        $lines[] = $sep;

        $summary = "  {$passed}/{$total} scenarios passed";
        $lines[] = '|' . $summary . str_repeat(' ', 99 - strlen($summary)) . '|';
        $lines[] = $sep;
        $lines[] = '';

        fwrite(STDERR, implode("\n", $lines) . "\n");
    }

    // ── Helpers ───────────────────────────────────────────────────────────

    private function criticalErrors(array $result): array
    {
        return array_values(array_filter(
            $result['errors'],
            fn (array $e): bool => $e['severity'] === 'critical',
        ));
    }

    private function record(string $surah, string $scenario, array $result, string $verdict): void
    {
        self::$report[] = [
            'surah'    => $surah,
            'scenario' => $scenario,
            'score'    => $result['accuracy_score'],
            'errors'   => count($result['errors']),
            'result'   => $verdict,
        ];
    }

    private function recordSkip(string $surah, string $scenario): void
    {
        self::$report[] = [
            'surah'    => $surah,
            'scenario' => $scenario,
            'score'    => 0.0,
            'errors'   => 0,
            'result'   => 'SKIP',
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S1 — Perfect recitation: score >= 95%, zero critical errors
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('perfectProvider')]
    public function test_s1_perfect_recitation(string $surah, array $ayahs, string $transcript): void
    {
        $result  = $this->engine->execute('', $transcript, $ayahs);
        $crits   = $this->criticalErrors($result);
        $ok      = $result['accuracy_score'] >= 95.0 && count($crits) === 0;
        $this->record($surah, 'S1: Perfect recitation', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertGreaterThanOrEqual(95.0, $result['accuracy_score'],
            "{$surah} perfect recitation should score >=95%");
        $this->assertCount(0, $crits,
            "{$surah} perfect recitation must have zero critical errors");
    }

    public static function perfectProvider(): array
    {
        return [
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                'بسم الله الرحمن الرحيم الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا الضالين',
            ],
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد',
            ],
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد',
            ],
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسواس الخناس الذي يوسوس في صدور الناس من الجنة والناس',
            ],
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                'والعصر ان الانسان لفي خسر الا الذين امنوا وعملوا الصالحات وتواصوا بالحق وتواصوا بالصبر',
            ],
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                'قل يا ايها الكافرون لا اعبد ما تعبدون ولا انتم عابدون ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S2 — Missing word: score < 100%, at least one error
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('missingWordProvider')]
    public function test_s2_missing_word(string $surah, array $ayahs, string $transcript): void
    {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $ok     = $result['accuracy_score'] < 100.0 && count($result['errors']) > 0;
        $this->record($surah, 'S2: Missing word', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertLessThan(100.0, $result['accuracy_score'],
            "{$surah}: missing word must reduce score");
        $this->assertNotEmpty($result['errors'],
            "{$surah}: missing word must produce an error");
    }

    public static function missingWordProvider(): array
    {
        return [
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                // drop "الضالين"
                'بسم الله الرحمن الرحيم الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا',
            ],
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                // drop "الصمد"
                'قل هو الله احد الله لم يلد ولم يولد ولم يكن له كفوا احد',
            ],
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                // drop "النفاثات"
                'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر في العقد ومن شر حاسد اذا حسد',
            ],
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                // drop "الخناس"
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسواس الذي يوسوس في صدور الناس من الجنة والناس',
            ],
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                // drop "بالصبر"
                'والعصر ان الانسان لفي خسر الا الذين امنوا وعملوا الصالحات وتواصوا بالحق وتواصوا',
            ],
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                // drop "الكافرون"
                'قل يا ايها لا اعبد ما تعبدون ولا انتم عابدون ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S3 — Extra word: score < 100%
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('extraWordProvider')]
    public function test_s3_extra_word(string $surah, array $ayahs, string $transcript): void
    {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $ok     = $result['accuracy_score'] < 100.0;
        $this->record($surah, 'S3: Extra word', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertLessThan(100.0, $result['accuracy_score'],
            "{$surah}: extra word must reduce score");
    }

    public static function extraWordProvider(): array
    {
        return [
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                // "امين" appended
                'بسم الله الرحمن الرحيم الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم امين غير المغضوب عليهم ولا الضالين',
            ],
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                // "كريم" inserted before "كفوا"
                'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كريم كفوا احد',
            ],
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                // extra "قل" at start of ayah 2
                'قل اعوذ برب الفلق قل من شر ما خلق ومن شر غاسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد',
            ],
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                // extra "رب" before "ملك"
                'قل اعوذ برب الناس رب ملك الناس اله الناس من شر الوسواس الخناس الذي يوسوس في صدور الناس من الجنة والناس',
            ],
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                // extra "والليل" before "والعصر"
                'والعصر ان الانسان لفي خسر الا الذين امنوا وعملوا والليل الصالحات وتواصوا بالحق وتواصوا بالصبر',
            ],
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                // extra "صدق" inside ayah 3 (within alignment window)
                'قل يا ايها الكافرون لا اعبد ما تعبدون ولا انتم عابدون صدق ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S4 — Incorrect word: CRITICAL_LAFAZ, score < 100%
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('incorrectWordProvider')]
    public function test_s4_incorrect_word(string $surah, array $ayahs, string $transcript): void
    {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $crits  = $this->criticalErrors($result);
        $ok     = count($crits) > 0 && $result['accuracy_score'] < 100.0;
        $this->record($surah, 'S4: Incorrect word', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertNotEmpty($crits,
            "{$surah}: wrong word must produce a CRITICAL_LAFAZ error");
        $this->assertLessThan(100.0, $result['accuracy_score']);
    }

    public static function incorrectWordProvider(): array
    {
        return [
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                // "الكريم" instead of "الرحمن"
                'بسم الله الكريم الرحيم الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا الضالين',
            ],
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                // "السميع" instead of "الصمد"
                'قل هو الله احد الله السميع لم يلد ولم يولد ولم يكن له كفوا احد',
            ],
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                // "سارق" instead of "غاسق"
                'قل اعوذ برب الفلق من شر ما خلق ومن شر سارق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد',
            ],
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                // "الشيطان" instead of "الوسواس"
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الشيطان الخناس الذي يوسوس في صدور الناس من الجنة والناس',
            ],
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                // "الطالحات" instead of "الصالحات"
                'والعصر ان الانسان لفي خسر الا الذين امنوا وعملوا الطالحات وتواصوا بالحق وتواصوا بالصبر',
            ],
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                // "المنافقون" instead of "الكافرون"
                'قل يا ايها المنافقون لا اعبد ما تعبدون ولا انتم عابدون ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S5 — Missing structural long vowel: CRITICAL_LAFAZ
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('structuralLongVowelProvider')]
    public function test_s5_missing_structural_long_vowel(
        string $surah,
        array $ayahs,
        string $transcript,
        string $corruptedWord,
    ): void {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $crits  = $this->criticalErrors($result);
        $ok     = count($crits) > 0 && $result['accuracy_score'] < 100.0;
        $this->record($surah, 'S5: Structural long vowel', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertNotEmpty($crits,
            "{$surah}: dropping long vowel in \"{$corruptedWord}\" must be CRITICAL_LAFAZ");
        $this->assertLessThan(100.0, $result['accuracy_score']);
    }

    public static function structuralLongVowelProvider(): array
    {
        return [
            // ي absent: الرحيم → الرحم  (changes word identity)
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                'بسم الله الرحمن الرحم الحمد لله رب العالمين الرحمن الرحم مالك يوم الدين اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا الضالين',
                'الرحيم → الرحم',
            ],
            // و absent: يولد → يلد  (different verb form)
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                'قل هو الله احد الله الصمد لم يلد ولم يلد ولم يكن له كفوا احد',
                'يولد → يلد',
            ],
            // ا absent: غاسق → غسق  (different word)
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                'قل اعوذ برب الفلق من شر ما خلق ومن شر غسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسد اذا حسد',
                'غاسق → غسق',
            ],
            // ا absent: الوسواس → الوسوس
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسوس الخناس الذي يوسوس في صدور الناس من الجنة والناس',
                'الوسواس → الوسوس',
            ],
            // و absent: تواصوا → تواصا  (verb changed)
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                'والعصر ان الانسان لفي خسر الا الذين امنوا وعملوا الصالحات وتواصا بالحق وتواصا بالصبر',
                'تواصوا → تواصا',
            ],
            // ا absent: الكافرون → الكفرون
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                'قل يا ايها الكفرون لا اعبد ما تعبدون ولا انتم عابدون ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
                'الكافرون → الكفرون',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S6 — Pronoun suffix ه removal: MEDIUM_RECITATION, score penalty,
    //      NOT critical. Only Al-Ikhlas has a natural له in target text.
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('pronounSuffixProvider')]
    public function test_s6_pronoun_suffix_removal(
        string $surah,
        array $ayahs,
        ?string $transcript,
    ): void {
        if ($transcript === null) {
            $this->recordSkip($surah, 'S6: Pronoun suffix (ه)');
            $this->markTestSkipped("{$surah} has no standalone pronoun-suffix word (له/عليه)");
        }

        $result = $this->engine->execute('', $transcript, $ayahs);
        $crits  = $this->criticalErrors($result);
        $ok     = $result['accuracy_score'] < 100.0
               && count($crits) === 0
               && count($result['errors']) > 0;
        $this->record($surah, 'S6: Pronoun suffix (ه)', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertLessThan(100.0, $result['accuracy_score'],
            "{$surah}: ه-suffix drop must reduce hafazan score");
        $this->assertCount(0, $crits,
            "{$surah}: ه-suffix drop is MEDIUM, not CRITICAL_LAFAZ");
        $this->assertNotEmpty($result['errors'],
            "{$surah}: ه-suffix drop must appear in errors list");
    }

    public static function pronounSuffixProvider(): array
    {
        return [
            // لَّهُ → ل  in ayah 4
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن ل كفوا احد',
            ],
            'Al-Fatihah' => ['Al-Fatihah', self::AL_FATIHAH, null],
            'Al-Falaq'   => ['Al-Falaq',   self::AL_FALAQ,   null],
            'An-Nas'     => ['An-Nas',      self::AN_NAS,     null],
            'Al-Asr'     => ['Al-Asr',      self::AL_ASR,     null],
            'Al-Kafirun' => ['Al-Kafirun',  self::AL_KAFIRUN, null],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S7 — Valid waqaf / STT tanwin-alif: advisory only, score >= 95%
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('validWaqafProvider')]
    public function test_s7_valid_waqaf(string $surah, array $ayahs, string $transcript): void
    {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $crits  = $this->criticalErrors($result);
        $ok     = $result['accuracy_score'] >= 95.0 && count($crits) === 0;
        $this->record($surah, 'S7: Valid waqaf (advisory)', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertGreaterThanOrEqual(95.0, $result['accuracy_score'],
            "{$surah}: waqaf/tanwin variation must not reduce hafazan score");
        $this->assertCount(0, $crits,
            "{$surah}: waqaf variation must not produce critical errors");
    }

    public static function validWaqafProvider(): array
    {
        return [
            // "اهدنا" → "اهدن" — final ا waqaf drop, advisory
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                'بسم الله الرحمن الرحيم الحمد لله رب العالمين الرحمن الرحيم مالك يوم الدين اياك نعبد واياك نستعين اهدن الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا الضالين',
            ],
            // STT tanwin-alif: "أحد" → "احدا" (wordsEquivalent = true)
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احدا',
            ],
            // STT tanwin-alif: "حاسد" → "حاسدا"
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر النفاثات في العقد ومن شر حاسدا اذا حسد',
            ],
            // STT tanwin-alif: "الخناس" ends in س, use "خناسا" (STT artifact)
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسواس الخناسا الذي يوسوس في صدور الناس من الجنة والناس',
            ],
            // STT tanwin-alif: "خسر" → "خسرا"
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                'والعصر ان الانسان لفي خسرا الا الذين امنوا وعملوا الصالحات وتواصوا بالحق وتواصوا بالصبر',
            ],
            // STT tanwin-alif: "عابد" → "عابدا" in ayah 4
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                'قل يا ايها الكافرون لا اعبد ما تعبدون ولا انتم عابدون ما اعبد ولا انا عابدا ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }

    // ══════════════════════════════════════════════════════════════════════
    // S8 — Ayah skipped: CRITICAL_LAFAZ, score < 100%
    // ══════════════════════════════════════════════════════════════════════

    #[DataProvider('ayahSkippedProvider')]
    public function test_s8_ayah_skipped(string $surah, array $ayahs, string $transcript): void
    {
        $result = $this->engine->execute('', $transcript, $ayahs);
        $crits  = $this->criticalErrors($result);
        $ok     = count($crits) > 0 && $result['accuracy_score'] < 100.0;
        $this->record($surah, 'S8: Ayah skipped', $result, $ok ? 'PASS' : 'FAIL');

        $this->assertNotEmpty($crits,
            "{$surah}: skipped ayah must produce critical errors");
        $this->assertLessThan(100.0, $result['accuracy_score'],
            "{$surah}: skipped ayah must reduce score");
    }

    public static function ayahSkippedProvider(): array
    {
        return [
            // Skip ayah 4: "مالك يوم الدين"
            'Al-Fatihah' => [
                'Al-Fatihah', self::AL_FATIHAH,
                'بسم الله الرحمن الرحيم الحمد لله رب العالمين الرحمن الرحيم اياك نعبد واياك نستعين اهدنا الصراط المستقيم صراط الذين انعمت عليهم غير المغضوب عليهم ولا الضالين',
            ],
            // Skip ayah 3: "لم يلد ولم يولد"
            'Al-Ikhlas' => [
                'Al-Ikhlas', self::AL_IKHLAS,
                'قل هو الله احد الله الصمد ولم يكن له كفوا احد',
            ],
            // Skip ayah 4: "ومن شر النفاثات في العقد"
            'Al-Falaq' => [
                'Al-Falaq', self::AL_FALAQ,
                'قل اعوذ برب الفلق من شر ما خلق ومن شر غاسق اذا وقب ومن شر حاسد اذا حسد',
            ],
            // Skip ayah 5: "الذي يوسوس في صدور الناس"
            'An-Nas' => [
                'An-Nas', self::AN_NAS,
                'قل اعوذ برب الناس ملك الناس اله الناس من شر الوسواس الخناس من الجنة والناس',
            ],
            // Skip ayah 2: "إن الإنسان لفي خسر"
            'Al-Asr' => [
                'Al-Asr', self::AL_ASR,
                'والعصر الا الذين امنوا وعملوا الصالحات وتواصوا بالحق وتواصوا بالصبر',
            ],
            // Skip ayah 2: "لا أعبد ما تعبدون"
            'Al-Kafirun' => [
                'Al-Kafirun', self::AL_KAFIRUN,
                'قل يا ايها الكافرون ولا انتم عابدون ما اعبد ولا انا عابد ما عبدتم ولا انتم عابدون ما اعبد لكم دينكم ولي دين',
            ],
        ];
    }
}
