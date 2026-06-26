<?php

namespace App\Modules\AI\Presentation\Http\Requests;

use App\Modules\AI\Infrastructure\Models\ValidationReview;
use Illuminate\Foundation\Http\FormRequest;

class SubmitReviewRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $types = implode(',', ValidationReview::DISAGREEMENT_TYPES);

        return [
            'reviewer_verdict'     => ['required', 'string', 'in:correct,incorrect,uncertain'],
            'disagreement_type'    => ['required', 'string', 'in:' . $types],
            'disputed_word_index'  => ['sometimes', 'nullable', 'integer', 'min:0'],
            'disputed_error_type'  => ['sometimes', 'nullable', 'string', 'max:60'],
            'session_tags'         => ['sometimes', 'nullable', 'array'],
            'session_tags.speed'   => ['sometimes', 'string', 'in:slow,normal,fast'],
            'session_tags.gender'  => ['sometimes', 'string', 'in:male,female,unknown'],
            'session_tags.accent'  => ['sometimes', 'string', 'max:60'],
            'reviewer_notes'       => ['sometimes', 'nullable', 'string', 'max:2000'],
        ];
    }
}
