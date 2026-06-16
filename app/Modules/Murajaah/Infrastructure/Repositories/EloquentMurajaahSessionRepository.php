<?php

namespace App\Modules\Murajaah\Infrastructure\Repositories;

use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class EloquentMurajaahSessionRepository implements MurajaahSessionRepository
{
    public function create(array $attributes): MurajaahSession
    {
        return MurajaahSession::query()->create($attributes)->load('surah');
    }

    public function find(string $id): MurajaahSession
    {
        return MurajaahSession::query()->with('surah')->findOrFail($id);
    }

    public function paginateForChild(string $childId, array $filters, int $perPage): LengthAwarePaginator
    {
        return MurajaahSession::query()
            ->with('surah')
            ->where('child_id', $childId)
            ->when($filters['status'] ?? null, fn ($query, $status) => $query->where('status', $status))
            ->when($filters['type'] ?? null, fn ($query, $type) => $query->where('murajaah_type', $type))
            ->orderByDesc('created_at')
            ->paginate($perPage)
            ->withQueryString();
    }

    public function update(MurajaahSession $session, array $attributes): MurajaahSession
    {
        $session->update($attributes);

        return $session->refresh()->load('surah');
    }

    public function complete(MurajaahSession $session, array $attributes): MurajaahSession
    {
        $session->update($attributes);

        return $session->refresh()->load(['surah', 'child']);
    }

    public function delete(MurajaahSession $session, string $deletedBy): void
    {
        $session->forceFill(['deleted_by' => $deletedBy, 'updated_by' => $deletedBy])->save();
        $session->delete();
    }
}
