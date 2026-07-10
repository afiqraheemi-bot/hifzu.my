<?php

namespace App\Modules\AI\Application\Actions;

use App\Modules\AI\Application\Contracts\TajwidAssessmentService;
use App\Modules\AI\Application\Services\QuranTextNormalizer;
use Illuminate\Support\Facades\Log;

class AssessRecitation
{
    /**
     * Minimum F1-style match score for a spoken slice to be considered a
     * valid match for an ayah during multi-ayah DP alignment.
     *
     * Lowered from 0.15 → 0.10 so that a user who reads a single word of a
     * long ayah can still anchor the alignment rather than having the ayah
     * fall through as "unread".
     */
    private const MIN_MATCH_SIMILARITY = 0.10;

    /**
     * Extra-word buffer added to the target-ayah length when computing the
     * maximum look-ahead window in alignAyahs().
     *
     * Raised from 4 → 6 to handle users who utter a few extra words before
     * or between ayahs (bismillah, stutter, repetition) without the window
     * cutting off the next ayah.
     */
    private const AYAH_WINDOW_BUFFER = 6;

    /**
     * The current Flutter STT provider does not expose vowel/phoneme duration.
     * If future providers include word timings, only obvious timing misses
     * should affect memorization score; borderline cases stay as tajwid notes.
     */
    private const OBVIOUS_MAD_OMISSION_MS = 300;

    private const OBVIOUS_SHORT_VOWEL_EXTENSION_MS = 1600;

    private const LOW_TRANSCRIPT_CONFIDENCE = 0.55;

    public function __construct(
        private readonly QuranTextNormalizer $normalizer,
        private readonly TajwidAssessmentService $tajwidService,
    ) {}

    // ── Public entry point ─────────────────────────────────────────────────

    public function execute(
        string $targetText,
        string $transcript,
        ?array $targetAyahs = null,
        array $speechMetadata = [],
    ): array {
        if (! is_array($targetAyahs) || count($targetAyahs) === 0) {
            return $this->executeFlat($targetText, $transcript, $speechMetadata);
        }

        $ayahs = $this->targetAyahs($targetText, $targetAyahs);
        $spokenWords = $this->normalizer->tokenize($transcript);

        if ($this->hasLowTranscriptConfidence($speechMetadata)) {
            return $this->lowConfidenceAssessment($targetText, $transcript, $ayahs, $spokenWords, $speechMetadata);
        }

        $alignedAyahs = $this->alignAyahs($ayahs, $spokenWords, $speechMetadata);
        $this->debugAssessment($targetText, $transcript, $speechMetadata, $ayahs, $spokenWords, $alignedAyahs);

        $words = [];
        $errors = [];
        $tajwidNotes = [];
        $totalTargetWords = 0;
        $totalCorrectWords = 0;
        $totalSpokenWords = 0;

        foreach ($alignedAyahs as $ayahAssessment) {
            foreach ($ayahAssessment['words'] as $word) {
                $words[] = $word;
                if ($word['target'] !== null) {
                    $totalTargetWords++;
                    if ($word['is_correct']) {
                        $totalCorrectWords++;
                    }
                }
                if ($word['spoken'] !== null) {
                    $totalSpokenWords++;
                }
            }
            foreach ($ayahAssessment['errors'] as $error) {
                $errors[] = $error;
            }
            foreach ($ayahAssessment['tajwid_notes'] as $note) {
                $tajwidNotes[] = $note;
            }
        }

        // Score based on word-level accuracy across all ayahs.
        // Extra spoken words (insertions) reduce the score the same way missing words do.
        $denominator = max($totalTargetWords, $totalSpokenWords, 1);
        $accuracy = $totalTargetWords === 0
            ? 0.0
            : round(($totalCorrectWords / $denominator) * 100, 2);

        return [
            'target_text' => $targetText,
            'transcript' => $transcript,
            'accuracy_score' => $accuracy,
            'tajwid_engine_status' => $this->tajwidService->status(),
            'tajwid_disclaimer' => $this->tajwidService->disclaimer(),
            'words' => $words,
            'errors' => $errors,
            'tajwid_notes' => $tajwidNotes,
            'ayahs' => $alignedAyahs,
        ];
    }

    // ── Single-ayah (Hafazan) path ─────────────────────────────────────────

    private function executeFlat(string $targetText, string $transcript, array $speechMetadata = []): array
    {
        $targetWords = $this->normalizer->tokenize($targetText);
        $spokenWords = $this->normalizer->tokenize($transcript);

        if ($this->hasLowTranscriptConfidence($speechMetadata)) {
            return $this->lowConfidenceAssessment($targetText, $transcript, [[
                'ayah' => 1,
                'text' => $targetText,
                'words' => $targetWords,
            ]], $spokenWords, $speechMetadata);
        }

        $max = max(count($targetWords), count($spokenWords), 1);
        $correct = 0;
        $words = [];
        $errors = [];
        $tajwidNotes = [];
        $hasCriticalError = false;

        $alignment = $this->alignWords($targetWords, $spokenWords);

        foreach ($alignment as $index => $pair) {
            $target = $pair['target'];
            $spoken = $pair['spoken'];
            $isCorrect = false;
            $errorType = null;
            $severity = null;

            if ($target !== null && $spoken !== null) {
                $classification = $this->classifyWord($target, $spoken, $speechMetadata, $pair['spoken_index'] ?? null);
                $isCorrect = $classification['is_correct'];
                $errorType = $classification['error_type'];
                $severity = $classification['severity'];

                if ($isCorrect) {
                    if (($classification['tajwid_note_type'] ?? null) !== null) {
                        $tajwidNotes[] = $this->tajwidNote(
                            $index,
                            1,
                            $target,
                            $spoken,
                            $classification['tajwid_note_type'],
                            $classification['tajwid_severity'] ?? 'warning',
                        );
                    }
                    if ($this->normalizer->stripNonArabic($target) !== $this->normalizer->stripNonArabic($spoken)
                        && $this->normalizer->stripDiacritics($target) === $this->normalizer->stripDiacritics($spoken)
                    ) {
                        $tajwidNotes[] = $this->tajwidNote(
                            $index,
                            1,
                            $target,
                            $spoken,
                            'harakat',
                            'warning',
                        );
                    }
                } elseif ($severity === 'critical') {
                    $hasCriticalError = true;
                }
            } elseif ($target !== null) {
                $errorType = 'missing_word';
                $severity = 'critical';
                $hasCriticalError = true;
            } else {
                $errorType = 'extra_word';
                $severity = 'critical';
                $hasCriticalError = true;
            }

            if ($isCorrect) {
                $correct++;
            } else {
                $errors[] = [
                    'index' => $index,
                    'ayah' => 1,
                    'target' => $target,
                    'spoken' => $spoken,
                    'error_type' => $errorType,
                    'severity' => $severity ?? $this->severityForError($errorType),
                    'confidence' => $errorType === 'pronunciation_uncertainty' ? 0.82 : 0.9,
                ];
            }

            $words[] = [
                'index' => $index,
                'ayah' => 1,
                'target' => $target,
                'spoken' => $spoken,
                'is_correct' => $isCorrect,
                'error_type' => $isCorrect ? null : $errorType,
                'severity' => $isCorrect ? null : ($severity ?? $this->severityForError($errorType)),
            ];
        }

        $accuracy = round(($correct / $max) * 100, 2);

        $ayahResult = [
            'ayah' => 1,
            'target_text' => $targetText,
            'spoken_text' => $transcript,
            'status' => $this->statusForSimilarity($accuracy / 100, count($spokenWords) > 0, $hasCriticalError),
            'confidence' => round($accuracy / 100, 2),
            'words' => $words,
            'errors' => $errors,
            'tajwid_notes' => $tajwidNotes,
        ];

        $result = [
            'target_text' => $targetText,
            'transcript' => $transcript,
            'accuracy_score' => $accuracy,
            'tajwid_engine_status' => $this->tajwidService->status(),
            'tajwid_disclaimer' => $this->tajwidService->disclaimer(),
            'words' => $words,
            'errors' => $errors,
            'tajwid_notes' => $tajwidNotes,
            'ayahs' => [$ayahResult],
        ];

        $this->debugFlatAssessment($targetWords, $spokenWords, $words, $targetText, $transcript, $speechMetadata);

        return $result;
    }

    // ── Target ayah parsing ────────────────────────────────────────────────

    private function targetAyahs(string $targetText, ?array $targetAyahs): array
    {
        if (is_array($targetAyahs) && count($targetAyahs) > 0) {
            return array_values(array_map(
                fn (array $ayah): array => [
                    'ayah' => (int) ($ayah['ayah'] ?? $ayah['ayah_number'] ?? 1),
                    'text' => (string) ($ayah['text'] ?? ''),
                    'words' => $this->normalizer->tokenize((string) ($ayah['text'] ?? '')),
                ],
                $targetAyahs,
            ));
        }

        return [[
            'ayah' => 1,
            'text' => $targetText,
            'words' => $this->normalizer->tokenize($targetText),
        ]];
    }

    // ── Multi-ayah DP alignment ────────────────────────────────────────────

    /**
     * Align spoken words to the expected ayahs using dynamic programming.
     *
     * Each ayah is assigned the best-scoring contiguous slice of spoken words,
     * or marked as 'skipped' / 'unread' if no adequate slice is found.
     *
     * Key design decisions:
     * - The window per ayah is targetLength + AYAH_WINDOW_BUFFER words.
     *   This absorbs extra words the user might utter (bismillah, repetitions)
     *   without consuming words that belong to later ayahs.
     * - MIN_MATCH_SIMILARITY is intentionally low (0.10) so that even a
     *   single partially-matching word can anchor the alignment.
     * - The DP globally optimizes the total score, so a partial match for one
     *   ayah still leaves the remaining spoken words available for subsequent
     *   ayahs. Subsequent ayahs are NEVER marked 'unread' solely because a
     *   prior ayah was partially omitted.
     */
    private function alignAyahs(array $ayahs, array $spokenWords, array $speechMetadata = []): array
    {
        $count = count($ayahs);
        $spokenCount = count($spokenWords);
        $scores = array_fill(0, $count + 1, array_fill(0, $spokenCount + 1, 0.0));
        $choices = array_fill(0, $count, array_fill(0, $spokenCount + 1, null));

        for ($ayahIndex = $count - 1; $ayahIndex >= 0; $ayahIndex--) {
            for ($position = $spokenCount; $position >= 0; $position--) {
                $bestScore = $scores[$ayahIndex + 1][$position]; // option: skip this ayah
                $bestChoice = ['type' => 'skipped', 'start' => $position, 'end' => $position, 'score' => 0.0];
                $targetLength = max(1, count($ayahs[$ayahIndex]['words']));
                $maxEnd = min($spokenCount, $position + $targetLength + self::AYAH_WINDOW_BUFFER);

                for ($end = $position + 1; $end <= $maxEnd; $end++) {
                    $spokenSlice = array_slice($spokenWords, $position, $end - $position);
                    $matchScore = $this->ayahMatchScore($ayahs[$ayahIndex]['words'], $spokenSlice);

                    if ($matchScore < self::MIN_MATCH_SIMILARITY) {
                        continue;
                    }

                    $candidateScore = $this->alignmentScore($matchScore) + $scores[$ayahIndex + 1][$end];

                    if (
                        $candidateScore > $bestScore
                        || (abs($candidateScore - $bestScore) < 0.0001 && $matchScore > ($bestChoice['score'] ?? 0))
                    ) {
                        $bestScore = $candidateScore;
                        $bestChoice = [
                            'type' => 'matched',
                            'start' => $position,
                            'end' => $end,
                            'score' => $matchScore,
                        ];
                    }
                }

                $scores[$ayahIndex][$position] = $bestScore;
                $choices[$ayahIndex][$position] = $bestChoice;
            }
        }

        // Find the optimal starting position for the traceback.
        // If the user began with words not in the target (e.g. bismillah before
        // a surah), starting from position 0 would merge those prefix words into
        // the first ayah's window, lowering its score. Instead, we scan all
        // candidate start positions and pick the one that maximises the total
        // alignment score. A tiny prefix penalty (0.04 per skipped spoken word)
        // prevents the algorithm from unnecessarily skipping in-target words.
        $bestStart = 0;
        $bestStartScore = $scores[0][0];
        $prefixPenaltyPerWord = 0.04;

        for ($p = 1; $p <= $spokenCount; $p++) {
            $candidate = $scores[0][$p] - ($p * $prefixPenaltyPerWord);
            if ($candidate > $bestStartScore) {
                $bestStartScore = $candidate;
                $bestStart = $p;
            }
        }

        $position = $bestStart;
        $globalWordIndex = 0;
        $assessments = [];

        for ($ayahIndex = 0; $ayahIndex < $count; $ayahIndex++) {
            $choice = $choices[$ayahIndex][$position] ?? [
                'type' => 'skipped',
                'start' => $position,
                'end' => $position,
                'score' => 0.0,
            ];

            $ayah = $ayahs[$ayahIndex];
            $spokenSlice = $choice['type'] === 'matched'
                ? array_slice($spokenWords, $choice['start'], $choice['end'] - $choice['start'])
                : [];

            $assessment = $this->assessAyah(
                $ayah,
                $spokenSlice,
                (float) $choice['score'],
                $globalWordIndex,
                $choice['start'],
                $speechMetadata,
            );
            $globalWordIndex += count($assessment['words']);

            if ($choice['type'] === 'skipped') {
                $outOfOrder = $this->bestWindowScore($ayah['words'], $spokenWords) >= 0.9;
                $assessment['status'] = $outOfOrder ? 'incorrect' : 'unread';
                $assessment['confidence'] = $outOfOrder ? 0.88 : 0.92;
                $assessment['spoken_text'] = '';
                $assessment['tajwid_notes'] = [];
                $assessment['errors'] = [[
                    'index' => $globalWordIndex,
                    'ayah' => $ayah['ayah'],
                    'target' => $ayah['text'],
                    'spoken' => null,
                    'error_type' => $outOfOrder ? 'ayah_out_of_order' : 'skipped_ayah',
                    'severity' => 'critical',
                    'confidence' => $assessment['confidence'],
                ]];
                $assessment['words'] = $this->skippedWords($ayah, $globalWordIndex);
                $globalWordIndex += count($assessment['words']);
            } else {
                $position = $choice['end'];
            }

            $assessments[] = $assessment;
        }

        return $assessments;
    }

    // ── Per-ayah word-level assessment ─────────────────────────────────────

    private function assessAyah(
        array $ayah,
        array $spokenWords,
        float $similarity,
        int $globalWordIndex,
        int $spokenOffset = 0,
        array $speechMetadata = [],
    ): array {
        $alignment = $this->alignWords($ayah['words'], $spokenWords);
        $errors = [];
        $tajwidNotes = [];
        $words = [];
        $hasCriticalError = false;

        foreach ($alignment as $index => $pair) {
            $target = $pair['target'];
            $spoken = $pair['spoken'];
            $errorType = null;
            $severity = null;
            $isCorrect = false;

            if ($target !== null && $spoken !== null) {
                $spokenIndex = isset($pair['spoken_index']) ? $spokenOffset + $pair['spoken_index'] : null;
                $classification = $this->classifyWord($target, $spoken, $speechMetadata, $spokenIndex);
                $isCorrect = $classification['is_correct'];
                $errorType = $classification['error_type'];
                $severity = $classification['severity'];

                if ($isCorrect) {
                    if (($classification['tajwid_note_type'] ?? null) !== null) {
                        $tajwidNotes[] = $this->tajwidNote(
                            $globalWordIndex + $index,
                            $ayah['ayah'],
                            $target,
                            $spoken,
                            $classification['tajwid_note_type'],
                            $classification['tajwid_severity'] ?? 'warning',
                        );
                    }
                    if ($this->normalizer->stripNonArabic($target) !== $this->normalizer->stripNonArabic($spoken)
                        && $this->normalizer->stripDiacritics($target) === $this->normalizer->stripDiacritics($spoken)
                    ) {
                        $tajwidNotes[] = $this->tajwidNote(
                            $globalWordIndex + $index,
                            $ayah['ayah'],
                            $target,
                            $spoken,
                            'harakat',
                            'warning',
                        );
                    }
                } elseif ($severity === 'critical') {
                    $hasCriticalError = true;
                }
            } elseif ($target !== null) {
                $errorType = 'missing_word';
                $severity = 'critical';
                $hasCriticalError = true;
            } else {
                $errorType = 'extra_word';
                $severity = 'critical';
                $hasCriticalError = true;
            }

            if (! $isCorrect) {
                $errors[] = [
                    'index' => $globalWordIndex + $index,
                    'ayah' => $ayah['ayah'],
                    'target' => $target,
                    'spoken' => $spoken,
                    'error_type' => $errorType,
                    'severity' => $severity ?? $this->severityForError($errorType),
                    'confidence' => $errorType === 'pronunciation_uncertainty' ? 0.82 : 0.9,
                ];
            }

            $words[] = [
                'index' => $globalWordIndex + $index,
                'ayah' => $ayah['ayah'],
                'target' => $target,
                'spoken' => $spoken,
                'is_correct' => $isCorrect,
                'error_type' => $errorType,
                'severity' => $isCorrect ? null : ($severity ?? $this->severityForError($errorType)),
            ];
        }

        $status = $this->statusForSimilarity($similarity, count($spokenWords) > 0, $hasCriticalError);

        return [
            'ayah' => $ayah['ayah'],
            'target_text' => $ayah['text'],
            'spoken_text' => implode(' ', $spokenWords),
            'status' => $status,
            'confidence' => round($similarity, 2),
            'words' => $words,
            'errors' => $errors,
            'tajwid_notes' => $tajwidNotes,
        ];
    }

    private function skippedWords(array $ayah, int $globalWordIndex): array
    {
        return array_values(array_map(
            fn (string $word, int $index): array => [
                'index' => $globalWordIndex + $index,
                'ayah' => $ayah['ayah'],
                'target' => $word,
                'spoken' => null,
                'is_correct' => false,
                'error_type' => 'skipped_ayah',
                'severity' => 'critical',
            ],
            $ayah['words'],
            array_keys($ayah['words']),
        ));
    }

    // ── Word-level alignment (Levenshtein DP) ─────────────────────────────

    private function alignWords(array $targetWords, array $spokenWords): array
    {
        $targetCount = count($targetWords);
        $spokenCount = count($spokenWords);
        $costs = array_fill(0, $targetCount + 1, array_fill(0, $spokenCount + 1, 0.0));

        for ($i = 0; $i <= $targetCount; $i++) {
            $costs[$i][0] = $i;
        }
        for ($j = 0; $j <= $spokenCount; $j++) {
            $costs[0][$j] = $j;
        }

        for ($i = 1; $i <= $targetCount; $i++) {
            for ($j = 1; $j <= $spokenCount; $j++) {
                $substitution = $this->wordCost($targetWords[$i - 1], $spokenWords[$j - 1]);
                $costs[$i][$j] = min(
                    $costs[$i - 1][$j] + 1,
                    $costs[$i][$j - 1] + 1,
                    $costs[$i - 1][$j - 1] + $substitution,
                );
            }
        }

        $pairs = [];
        $i = $targetCount;
        $j = $spokenCount;

        while ($i > 0 || $j > 0) {
            if ($i > 0 && $j > 0) {
                $substitution = $this->wordCost($targetWords[$i - 1], $spokenWords[$j - 1]);
                if (abs($costs[$i][$j] - ($costs[$i - 1][$j - 1] + $substitution)) < 0.0001) {
                    array_unshift($pairs, [
                        'target' => $targetWords[$i - 1],
                        'spoken' => $spokenWords[$j - 1],
                        'target_index' => $i - 1,
                        'spoken_index' => $j - 1,
                    ]);
                    $i--;
                    $j--;

                    continue;
                }
            }

            if ($i > 0 && abs($costs[$i][$j] - ($costs[$i - 1][$j] + 1)) < 0.0001) {
                array_unshift($pairs, [
                    'target' => $targetWords[$i - 1],
                    'spoken' => null,
                    'target_index' => $i - 1,
                    'spoken_index' => null,
                ]);
                $i--;

                continue;
            }

            array_unshift($pairs, [
                'target' => null,
                'spoken' => $spokenWords[$j - 1],
                'target_index' => null,
                'spoken_index' => $j - 1,
            ]);
            $j--;
        }

        return $pairs;
    }

    // ── Match-scoring for ayah alignment DP ───────────────────────────────

    private function sequenceSimilarity(array $targetWords, array $spokenWords): float
    {
        $max = max(count($targetWords), count($spokenWords));
        if ($max === 0) {
            return 0.0;
        }

        $distance = 0.0;
        foreach ($this->alignWords($targetWords, $spokenWords) as $pair) {
            if ($pair['target'] === null || $pair['spoken'] === null) {
                $distance += 1;
            } else {
                $distance += $this->wordCost($pair['target'], $pair['spoken']);
            }
        }

        return max(0.0, 1 - ($distance / $max));
    }

    /**
     * F1-style token coverage: balances recall (target words found) with
     * precision (spoken words that were target words).
     *
     * Previous implementation used recall-only which caused the DP to greedily
     * consume extra spoken words into an ayah window (e.g. bismillah prefix)
     * even when those words didn't belong to the ayah, degrading alignment of
     * subsequent ayahs.
     */
    private function tokenCoverage(array $targetWords, array $spokenWords): float
    {
        if (count($targetWords) === 0 || count($spokenWords) === 0) {
            return 0.0;
        }

        $used = array_fill(0, count($spokenWords), false);
        $matched = 0;

        foreach ($targetWords as $target) {
            foreach ($spokenWords as $index => $spoken) {
                if ($used[$index]) {
                    continue;
                }

                if ($this->wordCost($target, $spoken) <= 0.3) {
                    $used[$index] = true;
                    $matched++;
                    break;
                }
            }
        }

        // Use max(target, spoken) denominator: penalizes both missing words
        // (recall) and extra words (precision) symmetrically.
        return $matched / max(count($targetWords), count($spokenWords));
    }

    private function ayahMatchScore(array $targetWords, array $spokenWords): float
    {
        return max(
            $this->sequenceSimilarity($targetWords, $spokenWords),
            $this->tokenCoverage($targetWords, $spokenWords),
        );
    }

    /**
     * Convert a match score into an alignment incentive value.
     *
     * Higher values cause the DP to prefer matching this ayah over skipping it.
     * The non-linear scale creates a clear preference for high-quality matches
     * while still rewarding partial matches enough to anchor alignment.
     */
    private function alignmentScore(float $similarity): float
    {
        return match (true) {
            $similarity >= 0.85 => 1.0 + $similarity,
            $similarity >= 0.4 => 0.45 + $similarity,
            default => 0.12 + $similarity,
        };
    }

    // ── Word cost & classification ─────────────────────────────────────────

    /**
     * Distance cost between two words for use in alignment DPs.
     *
     * Made more continuous (was a 3-step function) so the DP can
     * prefer "one wrong letter" over "completely wrong word" when choosing
     * which spoken word to align to which target word.
     *
     *   0.0 — identical after normalization
     *   0.3 — waqaf ending variant (e.g. final ا/ي/ه dropped)
     *   0.55 — 1 letter difference in core consonants
     *   0.75 — 2 letter differences
     *   0.88 — 3 letter differences
     *   1.0 — 4+ letter differences (completely different)
     */
    private function wordCost(string $target, string $spoken): float
    {
        $tNorm = $this->normalizer->normalizeForComparison($target);
        $sNorm = $this->normalizer->normalizeForComparison($spoken);

        if ($this->wordsEquivalent($tNorm, $sNorm)) {
            return 0.0;
        }

        $tCore = $this->normalizer->coreLetters($target);
        $sCore = $this->normalizer->coreLetters($spoken);

        if ($this->isFinalWaqafVariant($tCore, $sCore)) {
            return 0.3;
        }

        $distance = $this->unicodeDistance($tCore, $sCore);

        return match (true) {
            $distance <= 0 => 0.0,
            $distance === 1 => 0.55,
            $distance === 2 => 0.75,
            $distance === 3 => 0.88,
            default => 1.0,
        };
    }

    /**
     * Classify a word pair's accuracy for feedback generation.
     *
     * This is separate from wordCost() because alignment (wordCost) needs a
     * continuous cost, while feedback (classifyWord) needs discrete categories
     * that map to user-facing error messages.
     *
     * @return array{is_correct: bool, error_type: ?string, severity: ?string, tajwid_note_type?: string, tajwid_severity?: string}
     */
    private function classifyWord(string $target, string $spoken, array $speechMetadata = [], ?int $spokenIndex = null): array
    {
        $targetNormalized = $this->normalizer->normalizeForComparison($target);
        $spokenNormalized = $this->normalizer->normalizeForComparison($spoken);

        if ($this->wordsEquivalent($targetNormalized, $spokenNormalized)) {
            if (! $this->hasMandatoryMad($target) && $this->isObviousShortVowelOverextension($speechMetadata, $spokenIndex)) {
                return [
                    'is_correct' => true,
                    'error_type' => null,
                    'severity' => null,
                    'tajwid_note_type' => 'overextended_short_vowel',
                    'tajwid_severity' => 'warning',
                ];
            }

            return ['is_correct' => true, 'error_type' => null, 'severity' => null];
        }

        if ($this->hasMissingStructuralLongVowel($target, $spoken)) {
            return ['is_correct' => false, 'error_type' => 'missing_mandatory_mad', 'severity' => 'critical'];
        }

        if ($this->hasMissingMandatoryMad($target, $spoken)) {
            return [
                'is_correct' => true,
                'error_type' => null,
                'severity' => null,
                'tajwid_note_type' => 'missing_mandatory_mad',
                'tajwid_severity' => 'warning',
            ];
        }

        $targetCore = $this->normalizer->coreLetters($target);
        $spokenCore = $this->normalizer->coreLetters($spoken);

        if ($this->wordsEquivalent($targetCore, $spokenCore)) {
            return ['is_correct' => true, 'error_type' => null, 'severity' => null];
        }

        $droppedWaqafLetter = $this->droppedFinalWaqafLetter($targetCore, $spokenCore);
        if ($droppedWaqafLetter !== null) {
            if ($droppedWaqafLetter === 'ه') {
                return ['is_correct' => false, 'error_type' => 'waqaf_inconsistency', 'severity' => 'warning'];
            }

            return [
                'is_correct' => true,
                'error_type' => null,
                'severity' => null,
                'tajwid_note_type' => 'waqaf_inconsistency',
                'tajwid_severity' => 'warning',
            ];
        }

        $targetLength = $this->normalizer->length($targetCore);
        $spokenLength = $this->normalizer->length($spokenCore);
        $distance = $this->unicodeDistance($targetCore, $spokenCore);

        if ($spokenLength < $targetLength && $this->isSubsequence($spokenCore, $targetCore)) {
            return ['is_correct' => false, 'error_type' => 'missing_letter', 'severity' => 'critical'];
        }

        if ($distance === 1 && $spokenLength < $targetLength) {
            return ['is_correct' => false, 'error_type' => 'missing_letter', 'severity' => 'critical'];
        }

        if ($distance === 1 && $spokenLength === $targetLength) {
            return ['is_correct' => false, 'error_type' => 'incorrect_letter', 'severity' => 'critical'];
        }

        if ($distance <= 2 && min($targetLength, $spokenLength) >= 4) {
            return ['is_correct' => false, 'error_type' => 'incorrect_letter', 'severity' => 'critical'];
        }

        return ['is_correct' => false, 'error_type' => 'incorrect_word', 'severity' => 'critical'];
    }

    // ── Equivalence helpers ────────────────────────────────────────────────

    private function wordsEquivalent(string $target, string $spoken): bool
    {
        if ($target === $spoken) {
            return true;
        }

        if ($target === '') {
            return false;
        }

        // STT waqaf variant: final tanwin/fathah may be detected as a trailing
        // alif or soft ha. e.g. "أحدٌ" → "احدا", "الكوثر" → "الكوثره".
        if ($spoken === $target.'ا' && ! str_ends_with($target, 'ا')) {
            return true;
        }

        return $this->normalizer->length($target) >= 4
            && $spoken === $target.'ه'
            && ! str_ends_with($target, 'ه');
    }

    private function droppedFinalWaqafLetter(string $target, string $spoken): ?string
    {
        if ($target === '' || $spoken === '') {
            return null;
        }

        foreach (['ا', 'ي', 'ه'] as $letter) {
            if (
                $target === $spoken.$letter
                && $this->normalizer->length($target) - $this->normalizer->length($spoken) === 1
            ) {
                return $letter;
            }
        }

        return null;
    }

    private function isFinalWaqafVariant(string $target, string $spoken): bool
    {
        if ($target === '' || $spoken === '') {
            return false;
        }

        return (
            $target === $spoken.'ا'
            || $target === $spoken.'ي'
            || $target === $spoken.'ه'
        ) && $this->normalizer->length($target) - $this->normalizer->length($spoken) === 1;
    }

    // ── Status derivation ─────────────────────────────────────────────────

    private function statusForSimilarity(float $similarity, bool $hasSpeech, bool $hasCriticalError): string
    {
        if (! $hasSpeech) {
            return 'unread';
        }

        if ($hasCriticalError && $similarity >= 0.4) {
            return 'partial';
        }

        return match (true) {
            $similarity >= 0.85 => 'correct',
            $similarity >= 0.4 => 'partial',
            default => 'incorrect',
        };
    }

    // ── Mandatory mad detection ────────────────────────────────────────────

    private function hasMissingMandatoryMad(string $target, string $spoken): bool
    {
        if (! $this->hasMandatoryMad($target)) {
            return false;
        }

        $targetBare = $this->normalizer->bareLetters($target);
        $spokenBare = $this->normalizer->bareLetters($spoken);

        if ($targetBare === $spokenBare) {
            return false;
        }

        foreach ($this->mandatoryMadPatterns($targetBare) as $pattern) {
            if (! str_contains($spokenBare, $pattern)) {
                return true;
            }
        }

        return false;
    }

    private function hasMissingStructuralLongVowel(string $target, string $spoken): bool
    {
        if (! $this->hasMandatoryMad($target)) {
            return false;
        }

        $targetBare = $this->normalizer->bareLetters($target);
        $spokenBare = $this->normalizer->bareLetters($spoken);

        if ($targetBare === $spokenBare) {
            return false;
        }

        $chars = $this->normalizer->characters($targetBare);
        $count = count($chars);

        for ($index = 0; $index < $count; $index++) {
            $char = $chars[$index];
            $next = $chars[$index + 1] ?? null;

            // A plain long-vowel letter in non-initial, non-final position that is
            // NOT immediately followed by hamza (ء). Its absence changes word identity.
            // Hamza-adjacent patterns (مد واجب متصل, e.g. "اء" in "جَاءَ") are
            // excluded and handled as advisory by hasMissingMandatoryMad().
            if (
                in_array($char, ['ا', 'و', 'ي'], true)
                && $index > 0
                && $index < $count - 1
                && $next !== 'ء'
                && ! str_contains($spokenBare, $char)
            ) {
                return true;
            }
        }

        return false;
    }

    private function hasMandatoryMad(string $word): bool
    {
        return count($this->mandatoryMadPatterns($this->normalizer->bareLetters($word))) > 0;
    }

    /**
     * @return list<string>
     */
    private function mandatoryMadPatterns(string $bareWord): array
    {
        $patterns = [];
        $chars = $this->normalizer->characters($bareWord);
        $count = count($chars);

        for ($index = 0; $index < $count; $index++) {
            $char = $chars[$index];
            $next = $chars[$index + 1] ?? null;

            if ($char === 'آ') {
                $patterns[] = 'آ';
            }

            // Detect ا, و, ي as natural elongation letters (مد أصلي) when they
            // appear in a non-initial, non-final position. This catches patterns
            // like يَدْخُلُونَ (و between lam and nun) where STT may produce a
            // different notation (e.g. وْ with sukun) that is still a tajwid issue.
            if (in_array($char, ['ا', 'و', 'ي'], true) && $index > 0 && $index < $count - 1) {
                $patterns[] = $char;
            }

            if (in_array($char, ['ا', 'و', 'ي'], true) && $next === 'ء') {
                $patterns[] = $char.'ء';
            }
        }

        return array_values(array_unique($patterns));
    }

    // ── Unicode distance (Levenshtein on code points) ──────────────────────

    private function unicodeDistance(string $target, string $spoken): int
    {
        $targetChars = $this->normalizer->characters($target);
        $spokenChars = $this->normalizer->characters($spoken);
        $targetCount = count($targetChars);
        $spokenCount = count($spokenChars);
        $costs = array_fill(0, $targetCount + 1, array_fill(0, $spokenCount + 1, 0));

        for ($i = 0; $i <= $targetCount; $i++) {
            $costs[$i][0] = $i;
        }
        for ($j = 0; $j <= $spokenCount; $j++) {
            $costs[0][$j] = $j;
        }

        for ($i = 1; $i <= $targetCount; $i++) {
            for ($j = 1; $j <= $spokenCount; $j++) {
                $substitution = $targetChars[$i - 1] === $spokenChars[$j - 1] ? 0 : 1;
                $costs[$i][$j] = min(
                    $costs[$i - 1][$j] + 1,
                    $costs[$i][$j - 1] + 1,
                    $costs[$i - 1][$j - 1] + $substitution,
                );
            }
        }

        return $costs[$targetCount][$spokenCount];
    }

    private function isSubsequence(string $needle, string $haystack): bool
    {
        $needleChars = $this->normalizer->characters($needle);
        $haystackChars = $this->normalizer->characters($haystack);
        $position = 0;

        foreach ($haystackChars as $char) {
            if (($needleChars[$position] ?? null) === $char) {
                $position++;
            }
            if ($position === count($needleChars)) {
                return true;
            }
        }

        return count($needleChars) === 0;
    }

    // ── Best-window search for out-of-order detection ─────────────────────

    private function bestWindowScore(array $targetWords, array $spokenWords): float
    {
        $targetLength = max(1, count($targetWords));
        $best = 0.0;

        for ($start = 0; $start < count($spokenWords); $start++) {
            $maxEnd = min(count($spokenWords), $start + $targetLength + self::AYAH_WINDOW_BUFFER);
            for ($end = $start + 1; $end <= $maxEnd; $end++) {
                $best = max($best, $this->ayahMatchScore(
                    $targetWords,
                    array_slice($spokenWords, $start, $end - $start),
                ));
            }
        }

        return $best;
    }

    // ── Severity lookup ────────────────────────────────────────────────────

    private function severityForError(?string $errorType): string
    {
        return match ($errorType) {
            'missing_word',
            'skipped_ayah',
            'ayah_out_of_order',
            'incorrect_word',
            'incorrect_letter',
            'missing_letter',
            'missing_mandatory_mad' => 'critical',
            'extra_word',
            'pronunciation_uncertainty',
            'low_confidence_detection',
            'waqaf_inconsistency' => 'warning',
            default => 'ignore',
        };
    }

    private function tajwidNote(
        int $index,
        int $ayah,
        ?string $target,
        ?string $spoken,
        string $noteType,
        string $severity = 'warning',
    ): array {
        return [
            'index' => $index,
            'ayah' => $ayah,
            'target' => $target,
            'spoken' => $spoken,
            'note_type' => $noteType,
            'severity' => $severity,
        ];
    }

    private function isObviousShortVowelOverextension(array $speechMetadata, ?int $spokenIndex): bool
    {
        $duration = $this->wordDurationMs($speechMetadata, $spokenIndex);

        return $duration !== null && $duration > self::OBVIOUS_SHORT_VOWEL_EXTENSION_MS;
    }

    private function wordDurationMs(array $speechMetadata, ?int $spokenIndex): ?int
    {
        if ($spokenIndex === null || $spokenIndex < 0) {
            return null;
        }

        $timestamps = $speechMetadata['word_timestamps'] ?? null;
        if (! is_array($timestamps) || ! isset($timestamps[$spokenIndex]) || ! is_array($timestamps[$spokenIndex])) {
            return null;
        }

        $start = $timestamps[$spokenIndex]['start_ms'] ?? null;
        $end = $timestamps[$spokenIndex]['end_ms'] ?? null;
        if (! is_numeric($start) || ! is_numeric($end) || (int) $end <= (int) $start) {
            return null;
        }

        return (int) $end - (int) $start;
    }

    private function hasLowTranscriptConfidence(array $speechMetadata): bool
    {
        $confidence = $speechMetadata['transcript_confidence'] ?? null;
        if (! is_numeric($confidence)) {
            return false;
        }

        $confidence = (float) $confidence;

        return $confidence > 0 && $confidence < self::LOW_TRANSCRIPT_CONFIDENCE;
    }

    private function lowConfidenceAssessment(
        string $targetText,
        string $transcript,
        array $ayahs,
        array $spokenWords,
        array $speechMetadata,
    ): array {
        $assessments = [];
        $words = [];
        $wordIndex = 0;

        foreach ($ayahs as $ayah) {
            $ayahWords = array_values(array_map(
                function (string $word) use (&$wordIndex, $ayah): array {
                    return [
                        'index' => $wordIndex++,
                        'ayah' => $ayah['ayah'],
                        'target' => $word,
                        'spoken' => null,
                        'is_correct' => false,
                        'error_type' => 'low_confidence_detection',
                        'severity' => 'warning',
                    ];
                },
                $ayah['words'],
            ));

            $words = array_merge($words, $ayahWords);
            $assessments[] = [
                'ayah' => $ayah['ayah'],
                'target_text' => $ayah['text'],
                'spoken_text' => implode(' ', $spokenWords),
                'status' => 'low_confidence',
                'confidence' => (float) ($speechMetadata['transcript_confidence'] ?? 0),
                'words' => $ayahWords,
                'errors' => [],
                'tajwid_notes' => [[
                    'index' => max(0, $wordIndex - count($ayahWords)),
                    'ayah' => $ayah['ayah'],
                    'target' => $ayah['text'],
                    'spoken' => $transcript,
                    'note_type' => 'low_confidence_detection',
                    'severity' => 'warning',
                ]],
            ];
        }

        $this->debugAssessment($targetText, $transcript, $speechMetadata, $ayahs, $spokenWords, $assessments);

        return [
            'target_text' => $targetText,
            'transcript' => $transcript,
            'accuracy_score' => 0.0,
            'tajwid_engine_status' => $this->tajwidService->status(),
            'tajwid_disclaimer' => $this->tajwidService->disclaimer(),
            'words' => $words,
            'errors' => [],
            'tajwid_notes' => array_merge(...array_map(
                fn (array $ayah): array => $ayah['tajwid_notes'],
                $assessments,
            )),
            'ayahs' => $assessments,
        ];
    }

    // ── Debug logging (debug mode only) ───────────────────────────────────

    private function debugAssessment(
        string $targetText,
        string $transcript,
        array $speechMetadata,
        array $ayahs,
        array $spokenWords,
        array $alignedAyahs,
    ): void {
        if (! config('app.debug')) {
            return;
        }

        $normalizedTranscript = array_map(
            fn (string $w): string => $this->normalizer->normalizeForComparison($w),
            $spokenWords,
        );

        $totalTarget = 0;
        $totalCorrect = 0;
        $ayahLogs = [];

        foreach ($alignedAyahs as $i => $assessment) {
            $targetTokens = $ayahs[$i]['words'] ?? [];
            $normTarget = array_map(
                fn (string $w): string => $this->normalizer->normalizeForComparison($w),
                $targetTokens,
            );

            $wordAlignment = array_map(fn (array $w): array => [
                'target' => $w['target'],
                'norm_target' => $w['target'] !== null ? $this->normalizer->normalizeForComparison($w['target']) : null,
                'spoken' => $w['spoken'],
                'norm_spoken' => $w['spoken'] !== null ? $this->normalizer->normalizeForComparison($w['spoken']) : null,
                'letter_distance' => $w['target'] !== null && $w['spoken'] !== null
                    ? $this->unicodeDistance($this->normalizer->coreLetters($w['target']), $this->normalizer->coreLetters($w['spoken']))
                    : null,
                'is_correct' => $w['is_correct'],
                'error_type' => $w['error_type'],
            ], $assessment['words']);

            $missingTokens = array_values(array_map(
                fn (array $w): string => (string) $w['target'],
                array_filter($assessment['words'], fn (array $w): bool => $w['target'] !== null && $w['spoken'] === null),
            ));

            $ayahCorrect = count(array_filter($assessment['words'], fn (array $w): bool => $w['is_correct']));
            $ayahTotal = count(array_filter($assessment['words'], fn (array $w): bool => $w['target'] !== null));
            $totalTarget += $ayahTotal;
            $totalCorrect += $ayahCorrect;

            $ayahLogs[] = [
                'ayah' => $assessment['ayah'],
                'status' => $assessment['status'],
                'dp_score' => $assessment['confidence'],
                'normalized_target' => implode(' ', $normTarget),
                'normalized_spoken' => $this->normalizer->normalizeForComparison($assessment['spoken_text']),
                'word_alignment' => $wordAlignment,
                'missing_tokens' => $missingTokens,
                'score_breakdown' => [
                    'correct' => $ayahCorrect,
                    'total' => $ayahTotal,
                    'pct' => $ayahTotal > 0 ? round($ayahCorrect / $ayahTotal * 100, 1) : 0.0,
                ],
            ];
        }

        Log::debug('Recitation assessment', [
            'target_text' => $targetText,
            'normalized_target' => $this->normalizer->normalizeForComparison($targetText),
            'raw_transcript' => $transcript,
            'normalized_transcript' => implode(' ', $normalizedTranscript),
            'confidence' => $speechMetadata['transcript_confidence'] ?? null,
            'transcript_alternatives' => $speechMetadata['transcript_alternatives'] ?? [],
            'word_confidence' => $speechMetadata['word_confidence'] ?? [],
            'timestamps' => $speechMetadata['word_timestamps'] ?? [],
            'utterance_timestamps' => $speechMetadata['utterance_timestamps'] ?? [],
            'raw_audio_duration_ms' => $speechMetadata['raw_audio_duration_ms'] ?? null,
            'ayahs' => $ayahLogs,
            'score_breakdown' => [
                'total_target_words' => $totalTarget,
                'total_correct_words' => $totalCorrect,
                'accuracy_score' => $totalTarget > 0 ? round($totalCorrect / $totalTarget * 100, 2) : 0.0,
            ],
        ]);
    }

    private function debugFlatAssessment(
        array $targetWords,
        array $spokenWords,
        array $words,
        string $targetText,
        string $transcript,
        array $speechMetadata = [],
    ): void {
        if (! config('app.debug')) {
            return;
        }

        $normTargetTokens = array_map(
            fn (string $w): string => $this->normalizer->normalizeForComparison($w),
            $targetWords,
        );
        $normSpokenTokens = array_map(
            fn (string $w): string => $this->normalizer->normalizeForComparison($w),
            $spokenWords,
        );

        $wordAlignment = array_map(fn (array $w): array => [
            'target' => $w['target'],
            'norm_target' => $w['target'] !== null ? $this->normalizer->normalizeForComparison($w['target']) : null,
            'spoken' => $w['spoken'],
            'norm_spoken' => $w['spoken'] !== null ? $this->normalizer->normalizeForComparison($w['spoken']) : null,
            'letter_distance' => $w['target'] !== null && $w['spoken'] !== null
                ? $this->unicodeDistance($this->normalizer->coreLetters($w['target']), $this->normalizer->coreLetters($w['spoken']))
                : null,
            'is_correct' => $w['is_correct'],
            'error_type' => $w['error_type'],
        ], $words);

        $missingTokens = array_values(array_map(
            fn (array $w): string => (string) $w['target'],
            array_filter($words, fn (array $w): bool => $w['target'] !== null && $w['spoken'] === null),
        ));

        $correct = count(array_filter($words, fn (array $w): bool => $w['is_correct']));
        $total = count(array_filter($words, fn (array $w): bool => $w['target'] !== null));

        Log::debug('Recitation flat assessment', [
            'target' => $targetText,
            'normalized_target' => implode(' ', $normTargetTokens),
            'raw_transcript' => $transcript,
            'normalized_transcript' => implode(' ', $normSpokenTokens),
            'confidence' => $speechMetadata['transcript_confidence'] ?? null,
            'transcript_alternatives' => $speechMetadata['transcript_alternatives'] ?? [],
            'word_confidence' => $speechMetadata['word_confidence'] ?? [],
            'timestamps' => $speechMetadata['word_timestamps'] ?? [],
            'utterance_timestamps' => $speechMetadata['utterance_timestamps'] ?? [],
            'raw_audio_duration_ms' => $speechMetadata['raw_audio_duration_ms'] ?? null,
            'word_alignment' => $wordAlignment,
            'missing_tokens' => $missingTokens,
            'score_breakdown' => [
                'correct' => $correct,
                'total' => $total,
                'accuracy_score' => $total > 0 ? round($correct / $total * 100, 2) : 0.0,
            ],
        ]);
    }
}
