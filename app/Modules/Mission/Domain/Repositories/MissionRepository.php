<?php

namespace App\Modules\Mission\Domain\Repositories;

use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Database\Eloquent\Collection;

interface MissionRepository
{
    public function forChild(string $childId): Collection;

    public function activeForChild(string $childId): ?Mission;

    public function cancelActiveForChild(string $childId, string $userId): void;

    public function createActive(string $childId, string $userId, array $attributes, array $surahs): Mission;

    public function findForChild(string $missionId, string $childId): Mission;

    public function activate(Mission $mission, string $userId): Mission;

    public function update(Mission $mission, array $attributes): Mission;

    public function cancel(Mission $mission, string $userId): Mission;
}
