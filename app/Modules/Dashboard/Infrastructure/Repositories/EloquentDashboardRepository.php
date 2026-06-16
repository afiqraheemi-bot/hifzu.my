<?php

namespace App\Modules\Dashboard\Infrastructure\Repositories;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Dashboard\Domain\Repositories\DashboardRepository;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Mission\Infrastructure\Models\Mission;

class EloquentDashboardRepository implements DashboardRepository
{
    public function memorizedVerseCount(string $childId): int
    {
        return MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('memorization_status', ['memorized', 'mastered'])
            ->count();
    }

    public function masteredAyahCount(string $childId): int
    {
        return MemorizationBank::query()
            ->where('child_id', $childId)
            ->where('memorization_status', 'mastered')
            ->count();
    }

    public function murajaahDueToday(string $childId): int
    {
        return MemorizationBank::query()
            ->where('child_id', $childId)
            ->where('next_revision_at', '<=', now())
            ->count();
    }

    public function activeMissionProgress(string $childId): ?array
    {
        $mission = Mission::query()
            ->with('missionSurahs')
            ->where('child_id', $childId)
            ->where('status', 'active')
            ->first();

        if (! $mission) {
            return null;
        }

        $completedSessions = HafazanSession::query()
            ->where('mission_id', $mission->id)
            ->where('status', 'completed')
            ->count();

        $targetAyahIds = $mission->missionSurahs
            ->flatMap(fn ($target) => Ayah::query()
                ->where('surah_id', $target->surah_id)
                ->whereBetween('ayah_number', [$target->start_ayah, $target->end_ayah])
                ->pluck('id'))
            ->unique();

        $memorizedAyahs = MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('ayah_id', $targetAyahIds)
            ->whereIn('memorization_status', ['memorized', 'mastered'])
            ->count();

        $targetAyahs = $targetAyahIds->count();

        return [
            'mission_id' => $mission->id,
            'title' => $mission->title,
            'status' => $mission->status,
            'target_sessions' => $mission->target_sessions,
            'completed_sessions' => $completedSessions,
            'target_ayahs' => $targetAyahs,
            'memorized_ayahs' => $memorizedAyahs,
            'percent_complete' => $targetAyahs > 0
                ? round(min($memorizedAyahs / $targetAyahs, 1) * 100, 2)
                : 0.0,
        ];
    }
}
