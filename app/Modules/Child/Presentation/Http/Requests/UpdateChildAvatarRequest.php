<?php

namespace App\Modules\Child\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateChildAvatarRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'avatar' => ['required', 'image', 'max:2048'],
        ];
    }
}
