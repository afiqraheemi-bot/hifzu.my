<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use Illuminate\Validation\ValidationException;

class CreateMurajaahSession
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly QuranRepository $quran,
        private readonly MurajaahSessionRepository $sessions,
    ) {}

    public function execute(string $childId, string $parentId, array $attributes): MurajaahSession
    {
        $this->children->findForParent($childId, $parentId);
        $surah = $this->quran->findSurah($attributes['surah_id']);

        if ($attributes['end_ayah'] > $surah->ayah_count) {
            throw ValidationException::withMessages([
                'end_ayah' => ['The ayah range exceeds the selected Surah.'],
            ]);
        }

        $status = $attributes['status'] ?? 'scheduled';

        return $this->sessions->create([
            ...$attributes,
            'child_id' => $childId,
            'status' => $status,
            'started_at' => $attributes['started_at'] ?? ($status === 'in_progress' ? now() : null),
            'created_by' => $parentId,
            'updated_by' => $parentId,
        ]);
    }
}
