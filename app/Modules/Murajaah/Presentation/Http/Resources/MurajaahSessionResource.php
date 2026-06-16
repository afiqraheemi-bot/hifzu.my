<?php

namespace App\Modules\Murajaah\Presentation\Http\Resources;

use App\Modules\Hafazan\Presentation\Http\Resources\SurahResource;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MurajaahSessionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'surah_id' => $this->surah_id,
            'start_ayah' => $this->start_ayah,
            'end_ayah' => $this->end_ayah,
            'status' => $this->status,
            'murajaah_type' => $this->murajaah_type,
            'duration_seconds' => $this->duration_seconds,
            'accuracy_score' => $this->accuracy_score === null ? null : (float) $this->accuracy_score,
            'mistakes_count' => $this->mistakes_count,
            'xp_earned' => $this->xp_earned,
            'scheduled_at' => $this->scheduled_at,
            'started_at' => $this->started_at,
            'completed_at' => $this->completed_at,
            'surah' => new SurahResource($this->whenLoaded('surah')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
