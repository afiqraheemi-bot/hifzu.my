<?php

namespace App\Modules\AI\Infrastructure\Stt;

use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Data\SttTranscription;
use App\Modules\AI\Application\Data\SttWord;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use Illuminate\Http\UploadedFile;

class GoogleSpeechProvider implements SttProvider
{
    public function transcribe(UploadedFile $audio): SttTranscription
    {
        if (! is_string(config('stt.google.credentials')) || trim((string) config('stt.google.credentials')) === '') {
            throw new SttProviderUnavailableException('Google Speech credentials are not configured.');
        }

        throw new SttProviderUnavailableException(
            'Google Speech adapter is scaffolded; add authenticated Speech-to-Text v2 transport before enabling.',
        );
    }

    public function parseResponse(array $payload): SttTranscription
    {
        $result = $payload['results'][0] ?? [];
        $alternative = $result['alternatives'][0] ?? [];

        $words = array_map(
            fn (array $word): SttWord => new SttWord(
                text: (string) ($word['word'] ?? ''),
                start: $this->secondsFromOffset($word['startOffset'] ?? $word['start_time'] ?? null),
                end: $this->secondsFromOffset($word['endOffset'] ?? $word['end_time'] ?? null),
                confidence: isset($word['confidence']) ? (float) $word['confidence'] : null,
            ),
            array_values(array_filter($alternative['words'] ?? [], 'is_array')),
        );

        $alternatives = [];
        foreach (($result['alternatives'] ?? []) as $item) {
            if (! is_array($item)) {
                continue;
            }
            $alternatives[] = [
                'transcript' => (string) ($item['transcript'] ?? ''),
                'confidence' => isset($item['confidence']) ? (float) $item['confidence'] : null,
            ];
        }

        return new SttTranscription(
            transcript: (string) ($alternative['transcript'] ?? ''),
            confidence: isset($alternative['confidence']) ? (float) $alternative['confidence'] : null,
            words: $words,
            alternatives: $alternatives,
            raw: $payload,
        );
    }

    private function secondsFromOffset(mixed $value): ?float
    {
        if (! is_string($value) || $value === '') {
            return null;
        }

        return (float) rtrim($value, 's');
    }
}
