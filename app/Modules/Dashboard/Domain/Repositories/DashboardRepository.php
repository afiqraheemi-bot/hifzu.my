<?php

namespace App\Modules\Dashboard\Domain\Repositories;

interface DashboardRepository
{
    public function memorizedVerseCount(string $childId): int;

    public function masteredAyahCount(string $childId): int;

    public function murajaahDueToday(string $childId): int;

    public function activeMissionProgress(string $childId): ?array;
}
