<?php

namespace App\Modules\Hafazan\Domain\Repositories;

use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Database\Eloquent\Collection;

interface QuranRepository
{
    public function surahs(): Collection;

    public function findSurah(string $surahId): Surah;

    public function ayahs(string $surahId, ?int $from = null, ?int $to = null): Collection;
}
