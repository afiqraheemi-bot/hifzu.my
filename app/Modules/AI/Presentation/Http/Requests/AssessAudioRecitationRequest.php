<?php

namespace App\Modules\AI\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class AssessAudioRecitationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'audio' => ['required', 'file', 'max:20480'],
            'target_text' => ['required', 'string', 'max:10000'],
            'child_id' => ['sometimes', 'nullable', 'uuid'],
            'ayah_id' => ['sometimes', 'nullable', 'uuid'],
            'surah_number' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:114'],
            'ayah_number' => ['sometimes', 'nullable', 'integer', 'min:1', 'max:286'],
            'target_ayahs' => ['sometimes', 'array', 'max:286'],
            'target_ayahs.*.ayah' => ['required_with:target_ayahs', 'integer', 'min:1', 'max:286'],
            'target_ayahs.*.text' => ['required_with:target_ayahs', 'string', 'max:1000'],
            'audio_context_sample_rate' => ['sometimes', 'nullable', 'integer', 'min:8000', 'max:192000'],
            'flutter_recording_duration_ms' => ['sometimes', 'nullable', 'integer', 'min:0'],
        ];
    }
}
