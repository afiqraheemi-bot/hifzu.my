<?php

namespace App\Modules\Child\Domain\Repositories;

use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Database\Eloquent\Collection;

interface ChildRepository
{
    public function forParent(string $parentId): Collection;

    public function findForParent(string $id, string $parentId): Child;

    public function createForParent(string $parentId, array $attributes): Child;

    public function createForAccount(string $accountUserId, array $attributes, string $accountType): Child;

    public function update(Child $child, array $attributes): Child;

    public function delete(Child $child, string $deletedBy): void;
}
