<?php

namespace App\Modules\Mission\Infrastructure\Models;

use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class MissionSurah extends Model
{
    use HasUuids, SoftDeletes;

    protected $fillable = [
        'mission_id', 'surah_id', 'start_ayah', 'end_ayah',
        'sequence_order', 'created_by', 'updated_by', 'deleted_by',
    ];

    public function mission(): BelongsTo
    {
        return $this->belongsTo(Mission::class);
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }
}
