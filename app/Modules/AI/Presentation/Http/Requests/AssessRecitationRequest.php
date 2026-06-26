<?php

namespace App\Modules\AI\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class AssessRecitationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'target_text' => ['required', 'string', 'max:10000'],
            'transcript' => ['required', 'string', 'max:10000'],
            'child_id' => ['sometimes', 'nullable', 'uuid'],
            'ayah_id' => ['sometimes', 'nullable', 'uuid'],
            'surah_number' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:114'],
            'ayah_number' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:286'],
            'target_ayahs' => ['sometimes', 'array', 'max:286'],
            'target_ayahs.*.ayah' => ['required_with:target_ayahs', 'integer', 'min:1', 'max:286'],
            'target_ayahs.*.text' => ['required_with:target_ayahs', 'string', 'max:1000'],
            'transcript_confidence' => ['sometimes', 'nullable', 'numeric', 'min:-1', 'max:1'],
            'transcript_alternatives' => ['sometimes', 'array', 'max:10'],
            'transcript_alternatives.*.transcript' => ['sometimes', 'string', 'max:10000'],
            'transcript_alternatives.*.confidence' => ['sometimes', 'nullable', 'numeric', 'min:-1', 'max:1'],
            'word_confidence' => ['sometimes', 'array', 'max:1000'],
            'word_confidence.*.word' => ['sometimes', 'string', 'max:255'],
            'word_confidence.*.confidence' => ['sometimes', 'nullable', 'numeric', 'min:-1', 'max:1'],
            'word_timestamps' => ['sometimes', 'array', 'max:1000'],
            'word_timestamps.*.word' => ['sometimes', 'string', 'max:255'],
            'word_timestamps.*.start_ms' => ['required_with:word_timestamps', 'integer', 'min:0'],
            'word_timestamps.*.end_ms' => ['required_with:word_timestamps', 'integer', 'min:0'],
            'utterance_timestamps' => ['sometimes', 'array', 'max:1000'],
            'utterance_timestamps.*.text' => ['required_with:utterance_timestamps', 'string', 'max:10000'],
            'utterance_timestamps.*.start_ms' => ['required_with:utterance_timestamps', 'integer', 'min:0'],
            'utterance_timestamps.*.end_ms' => ['required_with:utterance_timestamps', 'integer', 'min:0'],
            'utterance_timestamps.*.confidence' => ['sometimes', 'nullable', 'numeric', 'min:-1', 'max:1'],
            'raw_audio_duration_ms' => ['sometimes', 'nullable', 'integer', 'min:0'],
        ];
    }
}
