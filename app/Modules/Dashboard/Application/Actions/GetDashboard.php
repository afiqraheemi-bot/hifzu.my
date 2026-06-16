<?php

namespace App\Modules\Dashboard\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Dashboard\Domain\Repositories\DashboardRepository;

class GetDashboard
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly DashboardRepository $dashboard,
    ) {}

    public function execute(string $childId, string $parentId): array
    {
        $child = $this->children->findForParent($childId, $parentId);

        return [
            'child' => $child,
            'memorized_verses' => [
                'count' => $this->dashboard->memorizedVerseCount($childId),
            ],
            'memorization' => [
                'mastered_ayahs' => $this->dashboard->masteredAyahCount($childId),
            ],
            'streak' => [
                'current' => $child->current_streak,
                'longest' => $child->longest_streak,
            ],
            'murajaah' => [
                'due_today' => $this->dashboard->murajaahDueToday($childId),
            ],
            'mission_progress' => $this->dashboard->activeMissionProgress($childId),
            'xp' => $this->xp($child),
        ];
    }

    private function xp(Child $child): array
    {
        $level = intdiv($child->total_xp, 100) + 1;

        return [
            'total' => $child->total_xp,
            'level' => $level,
            'next_level_xp' => $level * 100,
        ];
    }
}
