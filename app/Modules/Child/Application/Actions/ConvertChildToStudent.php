<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Auth\Application\DTOs\AuthResult;
use App\Modules\Auth\Domain\Repositories\UserRepository;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class ConvertChildToStudent
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly UserRepository $users,
    ) {}

    public function execute(string $childId, string $parentId, array $attributes, string $deviceName): AuthResult
    {
        return DB::transaction(function () use ($childId, $parentId, $attributes, $deviceName): AuthResult {
            $child = $this->children->findForParent($childId, $parentId);

            if ($child->account_user_id !== null) {
                throw ValidationException::withMessages([
                    'child' => ['This child profile already has its own account.'],
                ]);
            }

            $user = $this->users->createStudent([
                'name' => $attributes['name'] ?? $child->name,
                'email' => mb_strtolower($attributes['email']),
                'phone' => $attributes['phone'] ?? null,
                'password' => $attributes['password'],
            ]);

            $this->children->update($child, [
                'account_user_id' => $user->id,
                'account_type' => $attributes['account_type'],
                'updated_by' => $parentId,
            ]);

            return new AuthResult($user, $user->createToken($deviceName)->plainTextToken);
        });
    }
}
