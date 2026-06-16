<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;

class UpdateChild
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $id, string $parentId, array $attributes): Child
    {
        $child = $this->children->findForParent($id, $parentId);

        return $this->children->update($child, [...$attributes, 'updated_by' => $parentId]);
    }
}
