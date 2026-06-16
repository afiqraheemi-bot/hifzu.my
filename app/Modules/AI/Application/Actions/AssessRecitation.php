<?php

namespace App\Modules\AI\Application\Actions;

class AssessRecitation
{
    public function execute(string $targetText, string $transcript): array
    {
        $targetWords = $this->words($targetText);
        $spokenWords = $this->words($transcript);
        $max = max(count($targetWords), count($spokenWords));
        $correct = 0;
        $words = [];
        $errors = [];

        for ($index = 0; $index < $max; $index++) {
            $target = $targetWords[$index] ?? null;
            $spoken = $spokenWords[$index] ?? null;
            $isCorrect = $target !== null
                && $spoken !== null
                && $this->normalizeWord($target) === $this->normalizeWord($spoken);

            if ($isCorrect) {
                $correct++;
            } else {
                $errors[] = [
                    'index' => $index,
                    'target' => $target,
                    'spoken' => $spoken,
                ];
            }

            $words[] = [
                'index' => $index,
                'target' => $target,
                'spoken' => $spoken,
                'is_correct' => $isCorrect,
            ];
        }

        $accuracy = $max === 0 ? 0 : round(($correct / $max) * 100, 2);

        return [
            'target_text' => $targetText,
            'transcript' => $transcript,
            'accuracy_score' => $accuracy,
            'words' => $words,
            'errors' => $errors,
        ];
    }

    private function words(string $text): array
    {
        $normalized = trim(preg_replace('/\s+/u', ' ', $text) ?? '');
        if ($normalized === '') {
            return [];
        }

        return preg_split('/\s+/u', $normalized) ?: [];
    }

    private function normalizeWord(string $word): string
    {
        $word = preg_replace('/[\x{064B}-\x{065F}\x{0670}\x{06D6}-\x{06ED}]/u', '', $word) ?? $word;
        $word = str_replace(['ٱ', 'أ', 'إ', 'آ', 'ى', 'ة'], ['ا', 'ا', 'ا', 'ا', 'ي', 'ه'], $word);
        $word = preg_replace('/[^\p{Arabic}]/u', '', $word) ?? '';

        return $word;
    }
}
