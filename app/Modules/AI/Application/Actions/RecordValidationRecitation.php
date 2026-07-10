<?php

namespace App\Modules\AI\Application\Actions;

use App\Modules\AI\Infrastructure\Models\ValidationRecitation;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

class RecordValidationRecitation
{
    /**
     * Persist one production recitation to the validation dataset.
     *
     * @param  array<string, mixed>  $assessment  Full engine output from AssessRecitation::execute()
     * @param  array<string, mixed>  $context  {
     *                                         user_id: string|null,
     *                                         child_id: string|null,
     *                                         target_text: string,
     *                                         transcript: string,
     *                                         source: 'transcript'|'audio',
     *                                         stt_provider: string|null,
     *                                         stt_confidence: float|null,
     *                                         stt_latency_ms: int|null,
     *                                         word_timestamps_json: array|null,
     *                                         word_confidence_json: array|null,
     *                                         audio_duration_ms: int|null,
     *                                         debug_audio_path: string|null,
     *                                         target_ayahs: array|null,
     *                                         }
     */
    public function execute(array $assessment, array $context): ValidationRecitation
    {
        $errors = $assessment['errors'] ?? [];
        $warnings = array_filter($errors, fn ($e) => ($e['severity'] ?? '') === 'warning');
        $criticals = array_filter($errors, fn ($e) => ($e['severity'] ?? '') === 'critical');

        $childInfo = $this->resolveChildInfo($context['child_id'] ?? null);
        $audioPath = $this->persistAudio($context['debug_audio_path'] ?? null);
        $surahInfo = $this->resolveAyahRange($context['target_ayahs'] ?? null);

        $record = ValidationRecitation::create([
            'user_id' => $context['user_id'] ?? null,
            'child_id' => $context['child_id'] ?? null,
            'surah_slug' => $surahInfo['surah_slug'],
            'start_ayah' => $surahInfo['start_ayah'],
            'end_ayah' => $surahInfo['end_ayah'],
            'target_text' => $context['target_text'],
            'transcript' => $context['transcript'],
            'audio_path' => $audioPath,
            'audio_duration_ms' => $context['audio_duration_ms'] ?? null,
            'stt_provider' => $context['stt_provider'] ?? null,
            'stt_confidence' => $context['stt_confidence'] ?? null,
            'stt_latency_ms' => $context['stt_latency_ms'] ?? null,
            'word_timestamps_json' => $context['word_timestamps_json'] ?? null,
            'word_confidence_json' => $context['word_confidence_json'] ?? null,
            'accuracy_score' => $assessment['accuracy_score'],
            'critical_error_count' => count($criticals),
            'warning_count' => count($warnings),
            'tajwid_note_count' => count($assessment['tajwid_notes'] ?? []),
            'errors_json' => $errors,
            'words_json' => $assessment['words'] ?? [],
            'ayahs_json' => $assessment['ayahs'] ?? null,
            'tajwid_notes_json' => $assessment['tajwid_notes'] ?? null,
            'reciter_age_group' => $childInfo['age_group'],
            'reciter_age_months' => $childInfo['age_months'],
            'review_status' => 'not_reviewed',
            'source' => $context['source'] ?? 'transcript',
        ]);

        return $record;
    }

    private function resolveChildInfo(?string $childId): array
    {
        if ($childId === null) {
            return ['age_group' => null, 'age_months' => null];
        }

        $child = Child::find($childId);
        if ($child === null || $child->date_of_birth === null) {
            return ['age_group' => null, 'age_months' => null];
        }

        $ageMonths = (int) now()->diffInMonths($child->date_of_birth);

        return [
            'age_months' => $ageMonths,
            'age_group' => match (true) {
                $ageMonths < 144 => 'child',   // under 12
                $ageMonths < 216 => 'teen',    // 12–17
                default => 'adult',
            },
        ];
    }

    private function resolveAyahRange(?array $targetAyahs): array
    {
        if (empty($targetAyahs)) {
            return ['surah_slug' => null, 'start_ayah' => null, 'end_ayah' => null];
        }

        $ayahNumbers = array_column($targetAyahs, 'ayah');

        return [
            'surah_slug' => null, // surah slug not passed through current API — derive later if needed
            'start_ayah' => min($ayahNumbers),
            'end_ayah' => max($ayahNumbers),
        ];
    }

    private function persistAudio(?string $debugAudioPath): ?string
    {
        // The debug audio path is a temporary file that gets overwritten on the next request.
        // Copy it to the permanent validation storage before returning.
        if ($debugAudioPath === null) {
            return null;
        }

        if (! Storage::exists($debugAudioPath)) {
            return null;
        }

        $destination = 'validation/audio/'.now()->format('Y/m/d').'/'.basename($debugAudioPath);

        try {
            Storage::copy($debugAudioPath, $destination);

            return $destination;
        } catch (\Throwable $e) {
            Log::warning('validation: failed to persist audio', [
                'source' => $debugAudioPath,
                'destination' => $destination,
                'error' => $e->getMessage(),
            ]);

            return null;
        }
    }
}
