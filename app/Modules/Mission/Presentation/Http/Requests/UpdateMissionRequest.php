<?php

namespace App\Modules\Mission\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateMissionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'title' => ['sometimes', 'string', 'min:2', 'max:255'],
            'description' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'target_sessions' => ['sometimes', 'integer', 'min:0'],
            'target_ayahs' => ['sometimes', 'integer', 'min:1'],
            'xp_reward' => ['sometimes', 'integer', 'min:0'],
            'due_date' => ['sometimes', 'nullable', 'date'],
        ];
    }
}
