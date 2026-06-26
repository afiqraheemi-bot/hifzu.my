<?php

namespace App\Modules\AI\Application\Data;

class SttTranscription
{
    /**
     * @param  list<array{transcript: string, confidence?: float|null}>  $alternatives
     * @param  list<SttWord>  $words
     */
    public function __construct(
        public readonly string $transcript,
        public readonly ?float $confidence = null,
        public readonly array $words = [],
        public readonly array $alternatives = [],
        public readonly ?int $durationMs = null,
        public readonly array $raw = [],
    ) {}

    public function toAssessmentMetadata(): array
    {
        $metadata = [];

        if ($this->confidence !== null) {
            $metadata['transcript_confidence'] = $this->confidence;
        }

        if ($this->alternatives !== []) {
            $metadata['transcript_alternatives'] = $this->alternatives;
        }

        if ($this->words !== []) {
            $metadata['word_confidence'] = array_map(
                fn (SttWord $word): array => [
                    'word' => $word->text,
                    'confidence' => $word->confidence,
                ],
                $this->words,
            );

            $timedWords = array_values(array_filter(
                $this->words,
                fn (SttWord $word): bool => $word->startMs() !== null && $word->endMs() !== null,
            ));

            if ($timedWords !== []) {
                $metadata['word_timestamps'] = array_map(
                    fn (SttWord $word): array => [
                        'word' => $word->text,
                        'start_ms' => $word->startMs(),
                        'end_ms' => $word->endMs(),
                    ],
                    $timedWords,
                );
            }
        }

        if ($this->durationMs !== null) {
            $metadata['raw_audio_duration_ms'] = $this->durationMs;
        }

        return $metadata;
    }

    public function toArray(): array
    {
        return [
            'transcript' => $this->transcript,
            'confidence' => $this->confidence,
            'alternatives' => $this->alternatives,
            'words' => array_map(fn (SttWord $word): array => $word->toArray(), $this->words),
            'duration_ms' => $this->durationMs,
        ];
    }
}
