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
            'ayah_id' => ['sometimes', 'nullable', 'uuid'],
        ];
    }
}
