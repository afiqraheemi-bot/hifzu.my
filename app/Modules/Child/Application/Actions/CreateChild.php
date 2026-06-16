<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;

class CreateChild
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $parentId, array $attributes): Child
    {
        return $this->children->createForParent($parentId, $attributes);
    }
}
