<?php

namespace App\Modules\AI\Infrastructure\Models;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Infrastructure\Models\Child;
use Database\Factories\ValidationRecitationFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ValidationRecitation extends Model
{
    use HasFactory, HasUuids;

    protected $fillable = [
        'user_id',
        'child_id',
        'surah_slug',
        'start_ayah',
        'end_ayah',
        'target_text',
        'transcript',
        'audio_path',
        'audio_duration_ms',
        'stt_provider',
        'stt_confidence',
        'stt_latency_ms',
        'word_timestamps_json',
        'word_confidence_json',
        'accuracy_score',
        'critical_error_count',
        'warning_count',
        'tajwid_note_count',
        'errors_json',
        'words_json',
        'ayahs_json',
        'tajwid_notes_json',
        'reciter_age_group',
        'reciter_age_months',
        'user_reported_issue',
        'user_correction_text',
        'user_reported_at',
        'review_status',
        'review_count',
        'source',
    ];

    protected function casts(): array
    {
        return [
            'accuracy_score'      => 'decimal:2',
            'stt_confidence'      => 'decimal:4',
            'word_timestamps_json' => 'array',
            'word_confidence_json' => 'array',
            'errors_json'         => 'array',
            'words_json'          => 'array',
            'ayahs_json'          => 'array',
            'tajwid_notes_json'   => 'array',
            'user_reported_at'    => 'datetime',
        ];
    }

    protected static function newFactory(): ValidationRecitationFactory
    {
        return ValidationRecitationFactory::new();
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(ValidationReview::class, 'validation_recitation_id');
    }

    public function engineVerdict(float $passThreshold = 80.0): string
    {
        return (float) $this->accuracy_score >= $passThreshold ? 'passed' : 'failed';
    }
}
