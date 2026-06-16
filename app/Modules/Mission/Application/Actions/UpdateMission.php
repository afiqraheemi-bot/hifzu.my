<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;

class UpdateMission
{
    public function __construct(private readonly MissionRepository $missions) {}

    public function execute(Mission $mission, array $attributes, string $userId): Mission
    {
        return $this->missions->update($mission, [...$attributes, 'updated_by' => $userId]);
    }
}
