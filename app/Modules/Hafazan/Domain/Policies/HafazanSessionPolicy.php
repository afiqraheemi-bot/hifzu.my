<?php

namespace App\Modules\Hafazan\Domain\Policies;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Domain\Policies\Concerns\ChecksChildOwnership;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;

class HafazanSessionPolicy
{
    use ChecksChildOwnership;

    public function create(User $user, Child $child): bool
    {
        return $this->isActiveAccountHolder($user) && $this->userOwnsChild($user, $child);
    }

    public function view(User $user, HafazanSession $session): bool
    {
        return $this->isActiveAccountHolder($user)
            && $session->child()
                ->where(fn ($query) => $query->where('user_id', $user->id)->orWhere('account_user_id', $user->id))
                ->exists();
    }

    public function complete(User $user, HafazanSession $session): bool
    {
        return $this->view($user, $session) && $session->status === 'in_progress';
    }
}
