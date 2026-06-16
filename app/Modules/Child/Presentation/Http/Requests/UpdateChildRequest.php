<?php

namespace App\Modules\Child\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateChildRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'string', 'min:2', 'max:150'],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before_or_equal:today'],
            'gender' => ['sometimes', 'nullable', Rule::in(['male', 'female'])],
            'avatar_url' => ['sometimes', 'nullable', 'url', 'max:2048'],
            'learning_level' => ['sometimes', Rule::in(['beginner', 'intermediate', 'advanced'])],
        ];
    }
}
