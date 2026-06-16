<?php

namespace App\Modules\Murajaah\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class CreateMurajaahSessionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'surah_id' => ['required', 'uuid', 'exists:surahs,id'],
            'start_ayah' => ['required', 'integer', 'min:1'],
            'end_ayah' => ['required', 'integer', 'gte:start_ayah'],
            'murajaah_type' => ['required', Rule::in(['scheduled', 'manual', 'weak_ayah', 'mission'])],
            'status' => ['sometimes', Rule::in(['scheduled', 'in_progress'])],
            'scheduled_at' => ['nullable', 'date'],
            'started_at' => ['nullable', 'date'],
        ];
    }
}
