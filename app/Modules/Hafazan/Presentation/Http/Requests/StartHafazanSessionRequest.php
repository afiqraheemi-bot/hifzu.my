<?php

namespace App\Modules\Hafazan\Presentation\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StartHafazanSessionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'mission_id' => ['required', 'uuid', 'exists:missions,id'],
            'surah_id' => ['required', 'uuid', 'exists:surahs,id'],
            'start_ayah' => ['required', 'integer', 'min:1'],
            'end_ayah' => ['required', 'integer', 'gte:start_ayah'],
        ];
    }
}
