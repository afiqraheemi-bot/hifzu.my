<?php

namespace App\Modules\Auth\Application\DTOs;

use App\Modules\Auth\Infrastructure\Models\User;

readonly class AuthResult
{
    public function __construct(public User $user, public string $token) {}
}
