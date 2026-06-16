<?php

namespace App\Modules\Murajaah\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateMurajaahSessionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'status' => ['sometimes', Rule::in(['scheduled', 'in_progress', 'abandoned'])],
            'scheduled_at' => ['nullable', 'date'],
            'started_at' => ['nullable', 'date'],
            'duration_seconds' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
