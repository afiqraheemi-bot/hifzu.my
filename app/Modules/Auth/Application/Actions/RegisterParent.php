<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Application\DTOs\AuthResult;
use App\Modules\Auth\Domain\Repositories\UserRepository;
use Illuminate\Support\Facades\DB;

class RegisterParent
{
    public function __construct(private readonly UserRepository $users) {}

    public function execute(array $attributes, string $deviceName): AuthResult
    {
        return DB::transaction(function () use ($attributes, $deviceName): AuthResult {
            $user = $this->users->createParent([
                ...$attributes,
                'email' => mb_strtolower($attributes['email']),
            ]);

            return new AuthResult($user, $user->createToken($deviceName)->plainTextToken);
        });
    }
}
