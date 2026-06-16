<?php

namespace App\Modules\Hafazan\Infrastructure\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Surah extends Model
{
    use HasUuids, SoftDeletes;

    protected $guarded = [];

    public function ayahs(): HasMany
    {
        return $this->hasMany(Ayah::class)->orderBy('ayah_number');
    }
}
