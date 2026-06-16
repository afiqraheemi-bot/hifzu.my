<?php

namespace App\Modules\Hafazan\Application\Actions;

use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use Illuminate\Database\Eloquent\Collection;

class ListAyahs
{
    public function __construct(private readonly QuranRepository $quran) {}

    public function execute(string $surahId, ?int $from = null, ?int $to = null): Collection
    {
        $this->quran->findSurah($surahId);

        return $this->quran->ayahs($surahId, $from, $to);
    }
}
