<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use Illuminate\Database\Eloquent\Collection;

class ListChildren
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $parentId): Collection
    {
        return $this->children->forParent($parentId);
    }
}
