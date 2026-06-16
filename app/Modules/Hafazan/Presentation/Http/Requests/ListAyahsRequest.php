<?php

namespace App\Modules\Hafazan\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class ListAyahsRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'from' => ['nullable', 'integer', 'min:1'],
            'to' => ['nullable', 'integer', 'min:1', 'gte:from'],
        ];
    }
}
