<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Application\DTOs\AuthResult;
use App\Modules\Auth\Domain\Repositories\UserRepository;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class LoginParent
{
    public function __construct(private readonly UserRepository $users) {}

    public function execute(string $email, string $password, string $deviceName): AuthResult
    {
        $user = $this->users->findByEmail($email);

        if (! $user || ! Hash::check($password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials are incorrect.'],
            ]);
        }

        if (! in_array($user->role, ['parent', 'student'], true) || $user->status !== 'active') {
            throw ValidationException::withMessages([
                'email' => ['This account cannot access the application.'],
            ]);
        }

        return new AuthResult($user, $user->createToken($deviceName)->plainTextToken);
    }
}
