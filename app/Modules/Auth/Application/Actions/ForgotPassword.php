<?php

namespace App\Modules\Auth\Application\Actions;

use Illuminate\Support\Facades\Password;

class ForgotPassword
{
    public function execute(string $email): void
    {
        Password::broker()->sendResetLink(['email' => $email]);
    }
}
