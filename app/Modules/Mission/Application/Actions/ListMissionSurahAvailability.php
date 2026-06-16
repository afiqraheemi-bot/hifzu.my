<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use App\Modules\Mission\Infrastructure\Models\MissionSurah;
use Illuminate\Support\Collection;

class ListMissionSurahAvailability
{
    public function __construct(private readonly ChildRepository $children) {}

    public function execute(string $childId, string $parentId): Collection
    {
        $this->children->findForParent($childId, $parentId);

        $activeRanges = MissionSurah::query()
            ->whereHas('mission', fn ($query) => $query
                ->where('child_id', $childId)
                ->where('status', 'active'))
            ->get(['surah_id', 'start_ayah', 'end_ayah'])
            ->groupBy('surah_id');

        $memorizedAyahs = MemorizationBank::query()
            ->where('child_id', $childId)
            ->with('ayah:id,surah_id,ayah_number')
            ->get()
            ->filter(fn (MemorizationBank $entry): bool => $entry->ayah !== null)
            ->groupBy(fn (MemorizationBank $entry): string => $entry->ayah->surah_id);

        return Surah::query()
            ->orderBy('surah_number')
            ->get()
            ->map(function (Surah $surah) use ($activeRanges, $memorizedAyahs): array {
                $ranges = $activeRanges->get($surah->id, collect())
                    ->map(fn (MissionSurah $range): array => [
                        'start_ayah' => $range->start_ayah,
                        'end_ayah' => $range->end_ayah,
                    ])
                    ->values();
                $ayahs = $memorizedAyahs->get($surah->id, collect())
                    ->map(fn (MemorizationBank $entry): int => $entry->ayah->ayah_number)
                    ->unique()
                    ->sort()
                    ->values();

                $status = match (true) {
                    $ayahs->count() >= $surah->ayah_count => 'fully_memorized',
                    $ranges->isNotEmpty() => 'active_mission',
                    $ayahs->isNotEmpty() => 'partially_memorized',
                    default => 'available',
                };

                return [
                    'id' => $surah->id,
                    'surah_number' => $surah->surah_number,
                    'name_arabic' => $surah->name_arabic,
                    'name_transliteration' => $surah->name_transliteration,
                    'ayah_count' => $surah->ayah_count,
                    'availability_status' => $status,
                    'active_mission_ranges' => $ranges,
                    'memorized_ayah_numbers' => $ayahs,
                ];
            });
    }
}
