<?php

namespace App\Modules\Child\Domain\Policies\Concerns;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Infrastructure\Models\Child;

trait ChecksChildOwnership
{
    protected function userOwnsChild(User $user, Child $child): bool
    {
        return $child->user_id === $user->id || $child->account_user_id === $user->id;
    }

    protected function isActiveAccountHolder(User $user): bool
    {
        return in_array($user->role, ['parent', 'student'], true) && $user->status === 'active';
    }
}
