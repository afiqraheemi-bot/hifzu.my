<?php

namespace App\Modules\BankHafazan\Domain\Repositories;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use Illuminate\Database\Eloquent\Collection;

interface MemorizationBankRepository
{
    public function allForChild(string $childId, ?string $status): Collection;

    public function dueForChild(string $childId, ?string $asOf, int $limit): Collection;

    public function firstOrNewForChildAndAyah(string $childId, string $ayahId): MemorizationBank;

    public function save(MemorizationBank $bank, array $attributes, string $userId): MemorizationBank;
}
