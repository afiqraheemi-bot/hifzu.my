<?php

namespace App\Modules\Child\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreChildRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'min:2', 'max:150'],
            'date_of_birth' => ['nullable', 'date', 'before_or_equal:today'],
            'gender' => ['nullable', Rule::in(['male', 'female'])],
            'avatar_url' => ['nullable', 'url', 'max:2048'],
            'learning_level' => ['sometimes', Rule::in(['beginner', 'intermediate', 'advanced'])],
        ];
    }
}
