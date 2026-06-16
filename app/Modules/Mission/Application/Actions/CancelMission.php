<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;

class CancelMission
{
    public function __construct(private readonly MissionRepository $missions) {}

    public function execute(Mission $mission, string $userId): Mission
    {
        return $this->missions->cancel($mission, $userId);
    }
}
