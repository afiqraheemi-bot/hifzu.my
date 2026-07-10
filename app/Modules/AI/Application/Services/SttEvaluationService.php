<?php

namespace App\Modules\AI\Application\Services;

use App\Modules\AI\Application\Data\SttTranscription;

class SttEvaluationService
{
    public function __construct(
        private readonly QuranTextNormalizer $normalizer,
    ) {}

    public function evaluate(string $targetText, SttTranscription $transcription): array
    {
        $targetWords = array_map(
            fn (string $word): string => $this->normalizer->normalizeForComparison($word),
            $this->normalizer->tokenize($targetText),
        );
        $detectedWords = array_map(
            fn (string $word): string => $this->normalizer->normalizeForComparison($word),
            $this->normalizer->tokenize($transcription->transcript),
        );
        $alignment = $this->align($targetWords, $detectedWords);

        $missing = [];
        $extra = [];
        $substitutions = 0;
        $insertions = 0;
        $deletions = 0;

        foreach ($alignment as $pair) {
            if ($pair['target'] !== null && $pair['detected'] === null) {
                $deletions++;
                $missing[] = $pair['target'];

                continue;
            }

            if ($pair['target'] === null && $pair['detected'] !== null) {
                $insertions++;
                $extra[] = $pair['detected'];

                continue;
            }

            if ($pair['target'] !== $pair['detected']) {
                $substitutions++;
                $missing[] = $pair['target'];
                $extra[] = $pair['detected'];
            }
        }

        $referenceCount = max(count($targetWords), 1);
        $wer = round(($substitutions + $insertions + $deletions) / $referenceCount, 4);

        return [
            'wer' => $wer,
            'missing_words' => array_values(array_filter($missing)),
            'extra_words' => array_values(array_filter($extra)),
            'confidence' => $transcription->confidence,
            'timestamps' => $transcription->toAssessmentMetadata()['word_timestamps'] ?? [],
            'breakdown' => [
                'substitutions' => $substitutions,
                'insertions' => $insertions,
                'deletions' => $deletions,
                'target_word_count' => count($targetWords),
                'detected_word_count' => count($detectedWords),
            ],
        ];
    }

    private function align(array $targetWords, array $detectedWords): array
    {
        $targetCount = count($targetWords);
        $detectedCount = count($detectedWords);
        $lcs = array_fill(0, $targetCount + 1, array_fill(0, $detectedCount + 1, 0));

        for ($i = 1; $i <= $targetCount; $i++) {
            for ($j = 1; $j <= $detectedCount; $j++) {
                $lcs[$i][$j] = $targetWords[$i - 1] === $detectedWords[$j - 1]
                    ? $lcs[$i - 1][$j - 1] + 1
                    : max($lcs[$i - 1][$j], $lcs[$i][$j - 1]);
            }
        }

        $pairs = [];
        $i = $targetCount;
        $j = $detectedCount;

        while ($i > 0 || $j > 0) {
            if ($i > 0 && $j > 0 && $targetWords[$i - 1] === $detectedWords[$j - 1]
                && $lcs[$i][$j] === $lcs[$i - 1][$j - 1] + 1) {
                array_unshift($pairs, [
                    'target' => $targetWords[$i - 1],
                    'detected' => $detectedWords[$j - 1],
                ]);
                $i--;
                $j--;

                continue;
            }

            if ($i > 0 && ($j === 0 || $lcs[$i - 1][$j] >= $lcs[$i][$j - 1])) {
                array_unshift($pairs, [
                    'target' => $targetWords[$i - 1],
                    'detected' => null,
                ]);
                $i--;

                continue;
            }

            if ($j > 0) {
                array_unshift($pairs, [
                    'target' => null,
                    'detected' => $detectedWords[$j - 1],
                ]);
                $j--;

                continue;
            }
        }

        return $pairs;
    }
}
