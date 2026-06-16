<?php

namespace App\Modules\Child\Infrastructure\Repositories;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Database\Eloquent\Collection;

class EloquentChildRepository implements ChildRepository
{
    public function forParent(string $parentId): Collection
    {
        return Child::query()
            ->where(fn ($query) => $query->where('user_id', $parentId)->orWhere('account_user_id', $parentId))
            ->latest()
            ->get();
    }

    public function findForParent(string $id, string $parentId): Child
    {
        return Child::query()
            ->where(fn ($query) => $query->where('user_id', $parentId)->orWhere('account_user_id', $parentId))
            ->findOrFail($id);
    }

    public function createForParent(string $parentId, array $attributes): Child
    {
        return Child::query()->create([
            ...$attributes,
            'user_id' => $parentId,
            'created_by' => $parentId,
            'updated_by' => $parentId,
        ]);
    }

    public function createForAccount(string $accountUserId, array $attributes, string $accountType): Child
    {
        return Child::query()->create([
            ...$attributes,
            'user_id' => null,
            'account_user_id' => $accountUserId,
            'account_type' => $accountType,
            'created_by' => $accountUserId,
            'updated_by' => $accountUserId,
        ]);
    }

    public function update(Child $child, array $attributes): Child
    {
        $child->update($attributes);

        return $child->refresh();
    }

    public function delete(Child $child, string $deletedBy): void
    {
        $child->forceFill(['deleted_by' => $deletedBy, 'updated_by' => $deletedBy])->save();
        $child->delete();
    }
}
