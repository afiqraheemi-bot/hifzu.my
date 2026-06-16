<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;

class GetActiveMission
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MissionRepository $missions,
    ) {}

    public function execute(string $childId, string $parentId): ?Mission
    {
        $this->children->findForParent($childId, $parentId);

        return $this->missions->activeForChild($childId);
    }
}
