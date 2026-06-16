<?php

namespace App\Modules\Mission\Domain\Policies;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Domain\Policies\Concerns\ChecksChildOwnership;
use App\Modules\Mission\Infrastructure\Models\Mission;

class MissionPolicy
{
    use ChecksChildOwnership;

    public function view(User $user, Mission $mission): bool
    {
        return $this->isActiveAccountHolder($user)
            && $mission->child()
                ->where(fn ($query) => $query->where('user_id', $user->id)->orWhere('account_user_id', $user->id))
                ->exists();
    }

    public function start(User $user, Mission $mission): bool
    {
        return $this->view($user, $mission) && in_array($mission->status, ['pending', 'active'], true);
    }

    public function update(User $user, Mission $mission): bool
    {
        return $this->view($user, $mission) && in_array($mission->status, ['pending', 'active'], true);
    }
}
