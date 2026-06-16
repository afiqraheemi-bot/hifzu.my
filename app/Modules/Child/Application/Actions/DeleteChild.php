<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;

class DeleteChild
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $id, string $parentId): void
    {
        $this->children->delete($this->children->findForParent($id, $parentId), $parentId);
    }
}
