<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Support\Facades\Password;
use Illuminate\Validation\ValidationException;

class ResetPassword
{
    public function execute(array $credentials): void
    {
        $status = Password::broker()->reset($credentials, function (User $user, string $password): void {
            $user->forceFill(['password' => $password])->save();
        });

        if ($status !== Password::PASSWORD_RESET) {
            throw ValidationException::withMessages([
                'email' => ['This password reset token is invalid or has expired.'],
            ]);
        }
    }
}
