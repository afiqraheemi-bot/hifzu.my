<?php

namespace App\Modules\BankHafazan\Infrastructure\Repositories;

use App\Modules\BankHafazan\Domain\Repositories\MemorizationBankRepository;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Carbon;

class EloquentMemorizationBankRepository implements MemorizationBankRepository
{
    public function allForChild(string $childId, ?string $status): Collection
    {
        return MemorizationBank::query()
            ->with('ayah.surah')
            ->where('child_id', $childId)
            ->when($status, fn ($query, string $status) => $query->where('memorization_status', $status))
            ->orderBy('next_revision_at')
            ->get();
    }

    public function dueForChild(string $childId, ?string $asOf, int $limit): Collection
    {
        $dueAt = $asOf === null
            ? now()
            : Carbon::parse($asOf)->endOfDay();

        return MemorizationBank::query()
            ->with('ayah.surah')
            ->where('child_id', $childId)
            ->where('next_revision_at', '<=', $dueAt)
            ->orderBy('next_revision_at')
            ->limit($limit)
            ->get();
    }

    public function firstOrNewForChildAndAyah(string $childId, string $ayahId): MemorizationBank
    {
        $bank = MemorizationBank::query()
            ->where('child_id', $childId)
            ->where('ayah_id', $ayahId)
            ->first();

        if ($bank) {
            return $bank;
        }

        $bank = new MemorizationBank;
        $bank->child_id = $childId;
        $bank->ayah_id = $ayahId;
        $bank->memorization_status = 'learning';
        $bank->ease_factor = 2.5;
        $bank->repetition_count = 0;
        $bank->interval_days = 1;
        $bank->successful_recalls = 0;
        $bank->failed_recalls = 0;

        return $bank;
    }

    public function save(MemorizationBank $bank, array $attributes, string $userId): MemorizationBank
    {
        $bank->fill($attributes);

        if (! $bank->exists) {
            $bank->created_by = $userId;
        }
        $bank->updated_by = $userId;
        $bank->save();

        return $bank;
    }
}
