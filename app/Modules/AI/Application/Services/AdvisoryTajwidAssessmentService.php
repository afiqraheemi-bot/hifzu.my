<?php

namespace App\Modules\AI\Application\Services;

use App\Modules\AI\Application\Contracts\TajwidAssessmentService;
use App\Modules\AI\Application\Data\TajwidAnalysisResult;

/**
 * Phase 2 implementation: advisory-only tajwid assessment.
 *
 * Deepgram returns a normalised Arabic transcript, not phoneme data. It cannot
 * reliably distinguish harakat, sukun, mad duration, ghunnah, makhraj, or
 * qalqalah differences. This service passes the transcript-derived notes
 * through as advisory, with a clear disclaimer, so the client never
 * misrepresents them as definitive tajwid judgements.
 *
 * Phase 3 roadmap — to replace this service, implement TajwidAssessmentService
 * with one of:
 *   • Forced alignment  — Montreal Forced Aligner + Quran Arabic lexicon
 *     (quantized Arabic Quran phoneme dictionary from EveryAyah dataset)
 *   • Phoneme model     — wav2vec2 / whisper fine-tuned on Quran recitations
 *     (e.g. tarteel-ai/whisper-base-ar-quran, or a custom makhraj classifier)
 *   • Human annotation  — upload audio + notes to a review queue; Quran
 *     teachers label errors; store in RecitationDataPoint for model training
 */
final class AdvisoryTajwidAssessmentService implements TajwidAssessmentService
{
    public function status(): string
    {
        return 'advisory_only';
    }

    public function disclaimer(): string
    {
        return 'Semakan tajwid terperinci sedang dibangunkan. Catatan di bawah adalah panduan awal sahaja dan mungkin tidak tepat sepenuhnya.';
    }

    /**
     * Pass through the transcript-level notes unchanged.
     * No audio analysis is performed; the notes were already derived from
     * normalised Deepgram output by AssessRecitation.
     */
    public function analyze(
        string $targetText,
        string $transcript,
        array $wordTimestamps,
        array $transcriptNotes,
        ?string $audioPath,
    ): TajwidAnalysisResult {
        return new TajwidAnalysisResult(
            engineStatus: $this->status(),
            disclaimer:   $this->disclaimer(),
            notes:        $transcriptNotes,
        );
    }
}
