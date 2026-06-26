<?php

namespace App\Modules\AI\Infrastructure\Models;

use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SttTranscriptionResult extends Model
{
    use HasUuids;

    protected $fillable = [
        'user_id',
        'provider_name',
        'transcript',
        'confidence',
        'words_json',
        'audio_duration_ms',
        'latency_ms',
    ];

    protected function casts(): array
    {
        return [
            'confidence' => 'decimal:4',
            'words_json' => 'array',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
