<?php

namespace App\Modules\AI\Application\Data;

class SttWord
{
    public function __construct(
        public readonly string $text,
        public readonly ?float $start = null,
        public readonly ?float $end = null,
        public readonly ?float $confidence = null,
    ) {}

    public function startMs(): ?int
    {
        return $this->start === null ? null : (int) round($this->start * 1000);
    }

    public function endMs(): ?int
    {
        return $this->end === null ? null : (int) round($this->end * 1000);
    }

    public function toArray(): array
    {
        return [
            'text' => $this->text,
            'start' => $this->start,
            'end' => $this->end,
            'confidence' => $this->confidence,
        ];
    }
}
