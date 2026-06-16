<?php

namespace App\Modules\Hafazan\Infrastructure\Models;

use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class HafazanSession extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'child_id', 'mission_id', 'surah_id', 'start_ayah', 'end_ayah',
        'status', 'duration_seconds', 'repetitions', 'accuracy_score',
        'mistakes_count', 'xp_earned', 'started_at', 'completed_at',
        'created_by', 'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'accuracy_score' => 'decimal:2',
            'started_at' => 'datetime',
            'completed_at' => 'datetime',
        ];
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function mission(): BelongsTo
    {
        return $this->belongsTo(Mission::class);
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }

    public function attempts(): HasMany
    {
        return $this->hasMany(HafazanAttempt::class)->orderBy('attempted_at');
    }
}
