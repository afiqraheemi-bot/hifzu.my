<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use Illuminate\Database\Eloquent\Collection;

class ListMissions
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MissionRepository $missions,
    ) {}

    public function execute(string $childId, string $parentId): Collection
    {
        $this->children->findForParent($childId, $parentId);

        return $this->missions->forChild($childId);
    }
}
