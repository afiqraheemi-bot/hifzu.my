<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Infrastructure\Models\User;

class DeleteAccount
{
    public function execute(User $user): void
    {
        $user->tokens()->delete();
        $user->forceFill(['deleted_by' => $user->id])->save();
        $user->delete();
    }
}
