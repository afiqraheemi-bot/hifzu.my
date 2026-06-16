<?php

namespace App\Modules\Murajaah\Infrastructure\Models;

use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class MurajaahSession extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'child_id', 'surah_id', 'start_ayah', 'end_ayah', 'status', 'murajaah_type',
        'duration_seconds', 'accuracy_score', 'mistakes_count', 'xp_earned',
        'scheduled_at', 'started_at', 'completed_at',
        'created_by', 'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'accuracy_score' => 'decimal:2',
            'scheduled_at' => 'datetime',
            'started_at' => 'datetime',
            'completed_at' => 'datetime',
        ];
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }

    public function isModifiable(): bool
    {
        return in_array($this->status, ['scheduled', 'in_progress'], true);
    }
}
