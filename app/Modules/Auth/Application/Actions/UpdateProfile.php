<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Domain\Repositories\UserRepository;
use App\Modules\Auth\Infrastructure\Models\User;

class UpdateProfile
{
    public function __construct(private readonly UserRepository $users) {}

    public function execute(User $user, array $attributes): User
    {
        return $this->users->update($user, $attributes);
    }
}
