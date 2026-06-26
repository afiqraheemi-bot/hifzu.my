<?php

namespace App\Modules\AI\Application\Data;

/**
 * Result returned by TajwidAssessmentService::analyze().
 *
 * @property-read string  $engineStatus   'advisory_only' | 'phoneme_model' | 'human_reviewed'
 * @property-read string  $disclaimer     Human-readable note for the UI
 * @property-read array   $notes          Tajwid notes — same shape as AssessRecitation tajwid_notes
 */
final class TajwidAnalysisResult
{
    /**
     * @param  array<int,array{index:int,ayah:int,target:string,spoken:string,note_type:string,severity:string}>  $notes
     */
    public function __construct(
        public readonly string $engineStatus,
        public readonly string $disclaimer,
        public readonly array $notes,
    ) {}

    public function toArray(): array
    {
        return [
            'engine_status' => $this->engineStatus,
            'disclaimer'    => $this->disclaimer,
            'notes'         => $this->notes,
        ];
    }
}
