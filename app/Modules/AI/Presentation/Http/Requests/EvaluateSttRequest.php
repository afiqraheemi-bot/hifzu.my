<?php

namespace App\Modules\AI\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class EvaluateSttRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'target_text' => ['required', 'string', 'max:10000'],
            'audio' => ['required', 'file', 'max:20480'],
        ];
    }
}
