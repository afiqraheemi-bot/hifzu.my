<?php

namespace App\Modules\Auth\Infrastructure\Repositories;

use App\Modules\Auth\Domain\Repositories\UserRepository;
use App\Modules\Auth\Infrastructure\Models\User;

class EloquentUserRepository implements UserRepository
{
    public function createParent(array $attributes): User
    {
        return User::query()->create([
            ...$attributes,
            'role' => 'parent',
            'status' => 'active',
        ]);
    }

    public function createStudent(array $attributes): User
    {
        return User::query()->create([
            ...$attributes,
            'role' => 'student',
            'status' => 'active',
        ]);
    }

    public function findByEmail(string $email): ?User
    {
        return User::query()->where('email', mb_strtolower($email))->first();
    }

    public function update(User $user, array $attributes): User
    {
        $user->update($attributes);

        return $user->refresh();
    }
}
