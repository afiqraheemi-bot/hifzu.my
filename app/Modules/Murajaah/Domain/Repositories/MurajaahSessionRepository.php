<?php

namespace App\Modules\Murajaah\Domain\Repositories;

use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

interface MurajaahSessionRepository
{
    public function create(array $attributes): MurajaahSession;

    public function find(string $id): MurajaahSession;

    public function paginateForChild(string $childId, array $filters, int $perPage): LengthAwarePaginator;

    public function update(MurajaahSession $session, array $attributes): MurajaahSession;

    public function complete(MurajaahSession $session, array $attributes): MurajaahSession;

    public function delete(MurajaahSession $session, string $deletedBy): void;
}
