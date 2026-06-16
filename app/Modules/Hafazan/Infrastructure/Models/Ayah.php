<?php

namespace App\Modules\Hafazan\Infrastructure\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class Ayah extends Model
{
    use HasUuids, SoftDeletes;

    protected $guarded = [];

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }
}
