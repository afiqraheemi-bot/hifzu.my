<?php

namespace App\Modules\Child\Infrastructure\Models;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Database\Factories\ChildFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Child extends Model
{
    use HasFactory, HasUuids, SoftDeletes;

    protected $fillable = [
        'user_id', 'account_user_id', 'account_type', 'name', 'date_of_birth', 'gender', 'avatar_url',
        'learning_level', 'total_xp', 'current_streak', 'longest_streak',
        'last_activity_date', 'created_by', 'updated_by', 'deleted_by',
    ];

    protected function casts(): array
    {
        return [
            'date_of_birth' => 'date',
            'last_activity_date' => 'date',
        ];
    }

    protected static function newFactory(): ChildFactory
    {
        return ChildFactory::new();
    }

    public function parent(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function accountUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'account_user_id');
    }

    public function missions(): HasMany
    {
        return $this->hasMany(Mission::class);
    }
}
