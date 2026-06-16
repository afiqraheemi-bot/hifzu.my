<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;

class GetChild
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $id, string $parentId): Child
    {
        return $this->children->findForParent($id, $parentId);
    }
}
