<?php

namespace App\Modules\BankHafazan\Infrastructure\Models;

use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class MemorizationBank extends Model
{
    use HasUuids, SoftDeletes;

    protected $table = 'memorization_bank';

    protected $fillable = [
        'child_id', 'ayah_id', 'latest_hafazan_session_id', 'memorization_status',
        'retention_score', 'successful_recalls', 'failed_recalls', 'repetition_count',
        'ease_factor', 'interval_days', 'memorized_at', 'last_reviewed_at', 'next_revision_at',
        'created_by', 'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'retention_score' => 'decimal:2',
            'ease_factor' => 'decimal:2',
            'memorized_at' => 'datetime',
            'last_reviewed_at' => 'datetime',
            'next_revision_at' => 'datetime',
        ];
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function ayah(): BelongsTo
    {
        return $this->belongsTo(Ayah::class);
    }

    public function latestHafazanSession(): BelongsTo
    {
        return $this->belongsTo(HafazanSession::class, 'latest_hafazan_session_id');
    }
}
