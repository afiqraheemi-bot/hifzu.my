<?php

namespace App\Modules\Mission\Application\Actions;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;
use App\Modules\Mission\Infrastructure\Models\MissionSurah;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SelectMission
{
    private const DUPLICATE_MESSAGE = 'Surah ini telah ditambah atau telah dihafal.';

    public function __construct(
        private readonly ChildRepository $children,
        private readonly MissionRepository $missions,
    ) {}

    public function execute(string $childId, string $parentId, array $attributes): Mission
    {
        $this->children->findForParent($childId, $parentId);
        $surahs = $attributes['surahs'];
        unset($attributes['surahs']);

        $this->validateAyahRanges($surahs);
        $this->validateAvailableRanges($childId, $surahs);
        $attributes['target_ayahs'] ??= array_sum(array_map(
            fn (array $surah): int => $surah['end_ayah'] - $surah['start_ayah'] + 1,
            $surahs,
        ));

        return DB::transaction(
            fn (): Mission => $this->missions->createActive(
                $childId,
                $parentId,
                $attributes,
                $surahs,
            ),
        );
    }

    private function validateAvailableRanges(string $childId, array $surahs): void
    {
        foreach ($surahs as $index => $surah) {
            $hasOverlap = MissionSurah::query()
                ->where('surah_id', $surah['surah_id'])
                ->where('start_ayah', '<=', $surah['end_ayah'])
                ->where('end_ayah', '>=', $surah['start_ayah'])
                ->whereHas('mission', fn ($query) => $query
                    ->where('child_id', $childId)
                    ->where('status', 'active'))
                ->exists();

            $ayahIds = Ayah::query()
                ->where('surah_id', $surah['surah_id'])
                ->whereBetween('ayah_number', [$surah['start_ayah'], $surah['end_ayah']])
                ->pluck('id');

            $hasMemorizedAyah = $ayahIds->isNotEmpty()
                && MemorizationBank::query()
                    ->where('child_id', $childId)
                    ->whereIn('ayah_id', $ayahIds)
                    ->exists();

            if ($hasOverlap || $hasMemorizedAyah) {
                throw ValidationException::withMessages([
                    "surahs.$index.start_ayah" => [self::DUPLICATE_MESSAGE],
                ]);
            }
        }
    }

    private function validateAyahRanges(array $surahs): void
    {
        $limits = Surah::query()
            ->whereIn('id', array_column($surahs, 'surah_id'))
            ->pluck('ayah_count', 'id');

        foreach ($surahs as $index => $surah) {
            if ($surah['end_ayah'] > ($limits[$surah['surah_id']] ?? 0)) {
                throw ValidationException::withMessages([
                    "surahs.$index.end_ayah" => ['The ayah range exceeds the selected Surah.'],
                ]);
            }
        }
    }
}
