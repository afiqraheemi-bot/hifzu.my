<?php

namespace App\Modules\Auth\Domain\Repositories;

use App\Modules\Auth\Infrastructure\Models\User;

interface UserRepository
{
    public function createParent(array $attributes): User;

    public function createStudent(array $attributes): User;

    public function findByEmail(string $email): ?User;

    public function update(User $user, array $attributes): User;
}
