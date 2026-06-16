<?php

namespace App\Modules\Hafazan\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Hafazan\Domain\Repositories\HafazanSessionRepository;
use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Validation\ValidationException;

class StartHafazanSession
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly QuranRepository $quran,
        private readonly HafazanSessionRepository $sessions,
    ) {}

    public function execute(string $childId, string $parentId, array $attributes): HafazanSession
    {
        $this->children->findForParent($childId, $parentId);
        $surah = $this->quran->findSurah($attributes['surah_id']);
        $mission = Mission::query()
            ->with('missionSurahs')
            ->where('child_id', $childId)
            ->where('status', 'active')
            ->findOrFail($attributes['mission_id']);

        if ($attributes['end_ayah'] > $surah->ayah_count) {
            throw ValidationException::withMessages([
                'end_ayah' => ['The ayah range exceeds the selected Surah.'],
            ]);
        }

        $isMissionRange = $mission->missionSurahs->contains(fn ($target): bool => $target->surah_id === $surah->id
            && $attributes['start_ayah'] >= $target->start_ayah
            && $attributes['end_ayah'] <= $target->end_ayah
        );

        if (! $isMissionRange) {
            throw ValidationException::withMessages([
                'start_ayah' => ['The selected ayah range is outside the active mission.'],
            ]);
        }

        return $this->sessions->create([
            ...$attributes,
            'child_id' => $childId,
            'status' => 'in_progress',
            'started_at' => now(),
            'created_by' => $parentId,
            'updated_by' => $parentId,
        ]);
    }
}
