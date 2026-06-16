<?php

namespace App\Modules\Hafazan\Application\Actions;

use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use Illuminate\Database\Eloquent\Collection;

class ListSurahs
{
    public function __construct(private readonly QuranRepository $quran) {}

    public function execute(): Collection
    {
        return $this->quran->surahs();
    }
}
