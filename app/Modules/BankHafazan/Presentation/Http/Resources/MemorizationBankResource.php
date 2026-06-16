<?php

namespace App\Modules\BankHafazan\Presentation\Http\Resources;

use App\Modules\Hafazan\Presentation\Http\Resources\AyahResource;
use App\Modules\Hafazan\Presentation\Http\Resources\SurahResource;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MemorizationBankResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'ayah_id' => $this->ayah_id,
            'latest_hafazan_session_id' => $this->latest_hafazan_session_id,
            'memorization_status' => $this->memorization_status,
            'retention_score' => $this->retention_score === null ? null : (float) $this->retention_score,
            'successful_recalls' => $this->successful_recalls,
            'failed_recalls' => $this->failed_recalls,
            'repetition_count' => $this->repetition_count,
            'ease_factor' => (float) $this->ease_factor,
            'interval_days' => $this->interval_days,
            'memorized_at' => $this->memorized_at,
            'last_reviewed_at' => $this->last_reviewed_at,
            'next_revision_at' => $this->next_revision_at,
            'ayah' => new AyahResource($this->whenLoaded('ayah')),
            'surah' => $this->whenLoaded(
                'ayah',
                fn () => new SurahResource($this->ayah->surah),
            ),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
