<?php

namespace App\Modules\Hafazan\Infrastructure\Repositories;

use App\Modules\Hafazan\Domain\Repositories\HafazanSessionRepository;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;

class EloquentHafazanSessionRepository implements HafazanSessionRepository
{
    public function create(array $attributes): HafazanSession
    {
        return HafazanSession::query()->create($attributes)->load(['surah', 'attempts.ayah']);
    }

    public function find(string $id): HafazanSession
    {
        return HafazanSession::query()->with(['surah', 'attempts.ayah'])->findOrFail($id);
    }

    public function complete(HafazanSession $session, array $attributes, array $attempts): HafazanSession
    {
        $session->update($attributes);
        $session->attempts()->createMany($attempts);

        return $session->refresh()->load(['surah', 'attempts.ayah', 'child']);
    }
}
