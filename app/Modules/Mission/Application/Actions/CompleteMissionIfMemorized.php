<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Mission\Infrastructure\Models\Mission;

class CompleteMissionIfMemorized
{
    public function execute(string $childId, string $userId, ?string $missionId = null): void
    {
        $missions = Mission::query()
            ->where('child_id', $childId)
            ->where('status', 'active')
            ->when($missionId, fn ($query, string $missionId) => $query->where('id', $missionId))
            ->with('missionSurahs')
            ->get();

        foreach ($missions as $mission) {
            $this->completeIfMemorized($mission, $childId, $userId);
        }
    }

    private function completeIfMemorized(Mission $mission, string $childId, string $userId): void
    {
        if ($mission->missionSurahs->isEmpty()) {
            return;
        }

        $targetAyahIds = $mission->missionSurahs
            ->flatMap(fn ($target) => Ayah::query()
                ->where('surah_id', $target->surah_id)
                ->whereBetween('ayah_number', [$target->start_ayah, $target->end_ayah])
                ->pluck('id'))
            ->unique();

        if ($targetAyahIds->isEmpty()) {
            return;
        }

        $memorizedCount = MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('ayah_id', $targetAyahIds)
            ->whereIn('memorization_status', ['memorized', 'mastered'])
            ->count();

        if ($memorizedCount === $targetAyahIds->count()) {
            $mission->update([
                'status' => 'completed',
                'completed_at' => now(),
                'updated_by' => $userId,
            ]);
        }
    }
}
