<?php

namespace App\Modules\Mission\Infrastructure\Models;

use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Mission extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'child_id', 'title', 'description', 'mission_type', 'status',
        'target_sessions', 'target_ayahs', 'xp_reward', 'start_date',
        'due_date', 'completed_at', 'created_by', 'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'start_date' => 'date',
            'due_date' => 'date',
            'completed_at' => 'datetime',
        ];
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function missionSurahs(): HasMany
    {
        return $this->hasMany(MissionSurah::class)->orderBy('sequence_order');
    }
}
