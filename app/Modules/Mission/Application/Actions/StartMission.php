<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Support\Facades\DB;

class StartMission
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MissionRepository $missions,
    ) {}

    public function execute(string $childId, string $missionId, string $parentId): Mission
    {
        $this->children->findForParent($childId, $parentId);
        $mission = $this->missions->findForChild($missionId, $childId);

        return DB::transaction(
            fn (): Mission => $this->missions->activate($mission, $parentId),
        );
    }
}
