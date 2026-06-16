<?php

namespace App\Modules\Mission\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SelectMissionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'title' => ['required', 'string', 'min:2', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
            'mission_type' => ['required', Rule::in(['memorization'])],
            'target_sessions' => ['sometimes', 'integer', 'min:0'],
            'target_ayahs' => ['sometimes', 'integer', 'min:1'],
            'xp_reward' => ['sometimes', 'integer', 'min:0'],
            'start_date' => ['sometimes', 'date'],
            'due_date' => ['nullable', 'date', 'after_or_equal:start_date'],
            'surahs' => ['required', 'array', 'min:1'],
            'surahs.*.surah_id' => ['required', 'uuid', 'distinct', 'exists:surahs,id'],
            'surahs.*.start_ayah' => ['required', 'integer', 'min:1'],
            'surahs.*.end_ayah' => ['required', 'integer', 'gte:surahs.*.start_ayah'],
            'surahs.*.sequence_order' => ['required', 'integer', 'min:1', 'distinct'],
        ];
    }
}
