<?php

namespace App\Modules\Hafazan\Infrastructure\Repositories;

use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Database\Eloquent\Collection;

class EloquentQuranRepository implements QuranRepository
{
    public function surahs(): Collection
    {
        return Surah::query()->orderBy('surah_number')->get();
    }

    public function findSurah(string $surahId): Surah
    {
        return Surah::query()->findOrFail($surahId);
    }

    public function ayahs(string $surahId, ?int $from = null, ?int $to = null): Collection
    {
        return Ayah::query()
            ->where('surah_id', $surahId)
            ->when($from !== null, fn ($query) => $query->where('ayah_number', '>=', $from))
            ->when($to !== null, fn ($query) => $query->where('ayah_number', '<=', $to))
            ->orderBy('ayah_number')
            ->get();
    }
}
