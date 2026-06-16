<?php

namespace App\Modules\Child\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;

class RecordChildProgress
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(Child $child, int $xpEarned, string $userId): Child
    {
        $today = now()->toDateString();
        $lastActivity = $child->last_activity_date?->toDateString();
        $yesterday = now()->subDay()->toDateString();

        $currentStreak = match ($lastActivity) {
            $today => $child->current_streak,
            $yesterday => $child->current_streak + 1,
            default => 1,
        };

        return $this->children->update($child, [
            'total_xp' => $child->total_xp + $xpEarned,
            'current_streak' => $currentStreak,
            'longest_streak' => max($child->longest_streak, $currentStreak),
            'last_activity_date' => $today,
            'updated_by' => $userId,
        ]);
    }
}
