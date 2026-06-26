<?php

namespace App\Modules\AI\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class FlagRecitationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'issue_type' => [
                'required',
                'string',
                'in:wrong_score,missing_error,false_error,other',
            ],
            'correction_text' => ['sometimes', 'nullable', 'string', 'max:1000'],
        ];
    }
}
