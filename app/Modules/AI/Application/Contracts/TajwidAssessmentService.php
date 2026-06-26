<?php

namespace App\Modules\AI\Application\Contracts;

use App\Modules\AI\Application\Data\TajwidAnalysisResult;

/**
 * Contract for the tajwid/pronunciation assessment layer.
 *
 * Phase 2 (current): AdvisoryTajwidAssessmentService — returns advisory notes
 * derived from the Deepgram transcript. Cannot reliably detect harakat, mad,
 * ghunnah, makhraj, or qalqalah errors; all notes are explicitly advisory.
 *
 * Phase 3 (future): PhonemeTajwidAssessmentService — backed by forced alignment
 * (e.g. Montreal Forced Aligner + Quran lexicon) or a Quran-specific phoneme
 * recognition model, enabling word-level pronunciation scoring.
 *
 * The engine status is propagated to every API response so clients can display
 * the appropriate disclaimer without hard-coding it in Flutter.
 */
interface TajwidAssessmentService
{
    /**
     * Machine-readable engine status included in every API response.
     *
     * Values:
     *   'advisory_only'    — transcript-level notes only; no audio analysis
     *   'phoneme_model'    — forced-alignment or phoneme model is active
     *   'human_reviewed'   — phoneme notes validated by a Quran teacher
     */
    public function status(): string;

    /**
     * Human-readable disclaimer for the current engine.
     * Shown directly in the Flutter "Catatan Tajwid" section.
     */
    public function disclaimer(): string;

    /**
     * Analyse a recitation and return tajwid notes.
     *
     * @param  array<int,array{word:string,start_ms:int,end_ms:int}>  $wordTimestamps
     * @param  array<int,array{note_type:string,severity:string,...}>  $transcriptNotes  Notes already derived from transcript alignment.
     * @return TajwidAnalysisResult
     */
    public function analyze(
        string $targetText,
        string $transcript,
        array $wordTimestamps,
        array $transcriptNotes,
        ?string $audioPath,
    ): TajwidAnalysisResult;
}
