<?php

namespace App\Modules\Auth\Application\Actions;

use App\Modules\Auth\Application\DTOs\AuthResult;
use App\Modules\Auth\Domain\Repositories\UserRepository;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use Illuminate\Support\Facades\DB;

class RegisterStudent
{
    public function __construct(
        private readonly UserRepository $users,
        private readonly ChildRepository $children,
    ) {}

    public function execute(array $attributes, string $deviceName): AuthResult
    {
        return DB::transaction(function () use ($attributes, $deviceName): AuthResult {
            $accountType = $attributes['account_type'];
            $dateOfBirth = $attributes['date_of_birth'] ?? null;

            $user = $this->users->createStudent([
                'name' => $attributes['name'],
                'email' => mb_strtolower($attributes['email']),
                'phone' => $attributes['phone'] ?? null,
                'password' => $attributes['password'],
            ]);

            $this->children->createForAccount($user->id, [
                'name' => $user->name,
                'date_of_birth' => $dateOfBirth,
            ], $accountType);

            return new AuthResult($user, $user->createToken($deviceName)->plainTextToken);
        });
    }
}
