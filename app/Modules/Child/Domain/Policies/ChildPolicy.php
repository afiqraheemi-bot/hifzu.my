<?php

namespace App\Modules\Child\Domain\Policies;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Domain\Policies\Concerns\ChecksChildOwnership;
use App\Modules\Child\Infrastructure\Models\Child;

class ChildPolicy
{
    use ChecksChildOwnership;

    public function viewAny(User $user): bool
    {
        return $this->isActiveAccountHolder($user);
    }

    public function create(User $user): bool
    {
        return $this->viewAny($user);
    }

    public function view(User $user, Child $child): bool
    {
        return $this->isActiveAccountHolder($user) && $this->userOwnsChild($user, $child);
    }

    public function update(User $user, Child $child): bool
    {
        return $this->view($user, $child);
    }

    public function delete(User $user, Child $child): bool
    {
        return $this->view($user, $child);
    }
}
