<?php

namespace App\Modules\Hafazan\Infrastructure\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class HafazanAttempt extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'hafazan_session_id', 'ayah_id', 'attempt_number', 'attempt_type',
        'result', 'accuracy_score', 'mistakes_count', 'repetitions',
        'duration_seconds', 'attempted_at', 'metadata', 'created_by',
        'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'accuracy_score' => 'decimal:2',
            'attempted_at' => 'datetime',
            'metadata' => 'array',
        ];
    }

    public function session(): BelongsTo
    {
        return $this->belongsTo(HafazanSession::class, 'hafazan_session_id');
    }

    public function ayah(): BelongsTo
    {
        return $this->belongsTo(Ayah::class);
    }
}
