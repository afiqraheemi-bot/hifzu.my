<?php

namespace App\Modules\AI\Infrastructure\Models;

use App\Modules\Auth\Infrastructure\Models\User;
use Database\Factories\ValidationReviewFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ValidationReview extends Model
{
    use HasFactory, HasUuids;

    public const DISAGREEMENT_TYPES = [
        'stt_error',
        'tokenizer_error',
        'alignment_error',
        'scoring_error',
        'ui_misunderstanding',
        'user_actually_correct',
        'no_disagreement',
    ];

    protected $fillable = [
        'validation_recitation_id',
        'reviewer_id',
        'engine_verdict',
        'reviewer_verdict',
        'disagreement_type',
        'disputed_word_index',
        'disputed_error_type',
        'session_tags',
        'reviewer_notes',
        'reviewed_at',
    ];

    protected function casts(): array
    {
        return [
            'session_tags'  => 'array',
            'reviewed_at'   => 'datetime',
        ];
    }

    protected static function newFactory(): ValidationReviewFactory
    {
        return ValidationReviewFactory::new();
    }

    public function recitation(): BelongsTo
    {
        return $this->belongsTo(ValidationRecitation::class, 'validation_recitation_id');
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewer_id');
    }
}
