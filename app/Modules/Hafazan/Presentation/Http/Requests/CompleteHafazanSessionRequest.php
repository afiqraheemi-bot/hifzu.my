<?php

namespace App\Modules\Hafazan\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class CompleteHafazanSessionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'duration_seconds' => ['required', 'integer', 'min:0'],
            'attempts' => ['required', 'array', 'min:1'],
            'attempts.*.ayah_id' => ['required', 'uuid', 'distinct', 'exists:ayahs,id'],
            'attempts.*.recalled' => ['required', 'boolean'],
            'attempts.*.repetitions' => ['required', 'integer', 'min:0'],
            'attempts.*.mistakes_count' => ['sometimes', 'integer', 'min:0'],
            'attempts.*.duration_seconds' => ['sometimes', 'integer', 'min:0'],
        ];
    }
}
