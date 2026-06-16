<?php

namespace App\Modules\Mission\Infrastructure\Repositories;

use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Database\Eloquent\Collection;

class EloquentMissionRepository implements MissionRepository
{
    public function forChild(string $childId): Collection
    {
        return Mission::query()
            ->with('missionSurahs.surah')
            ->where('child_id', $childId)
            ->latest()
            ->get();
    }

    public function activeForChild(string $childId): ?Mission
    {
        return Mission::query()
            ->with('missionSurahs.surah')
            ->where('child_id', $childId)
            ->where('status', 'active')
            ->latest('start_date')
            ->first();
    }

    public function cancelActiveForChild(string $childId, string $userId): void
    {
        Mission::query()
            ->where('child_id', $childId)
            ->where('status', 'active')
            ->update(['status' => 'cancelled', 'updated_by' => $userId]);
    }

    public function createActive(string $childId, string $userId, array $attributes, array $surahs): Mission
    {
        $mission = Mission::query()->create([
            ...$attributes,
            'child_id' => $childId,
            'status' => 'active',
            'start_date' => $attributes['start_date'] ?? now()->toDateString(),
            'created_by' => $userId,
            'updated_by' => $userId,
        ]);

        foreach ($surahs as $surah) {
            $mission->missionSurahs()->create([
                ...$surah,
                'created_by' => $userId,
                'updated_by' => $userId,
            ]);
        }

        return $mission->load('missionSurahs.surah');
    }

    public function findForChild(string $missionId, string $childId): Mission
    {
        return Mission::query()
            ->with('missionSurahs.surah')
            ->where('child_id', $childId)
            ->findOrFail($missionId);
    }

    public function activate(Mission $mission, string $userId): Mission
    {
        $mission->update([
            'status' => 'active',
            'start_date' => $mission->start_date ?? now()->toDateString(),
            'updated_by' => $userId,
        ]);

        return $mission->refresh()->load('missionSurahs.surah');
    }

    public function update(Mission $mission, array $attributes): Mission
    {
        $mission->update($attributes);

        return $mission->refresh()->load('missionSurahs.surah');
    }

    public function cancel(Mission $mission, string $userId): Mission
    {
        $mission->update(['status' => 'cancelled', 'updated_by' => $userId]);

        return $mission->refresh()->load('missionSurahs.surah');
    }
}
