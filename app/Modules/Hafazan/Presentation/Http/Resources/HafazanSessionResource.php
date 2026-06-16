<?php

namespace App\Modules\Hafazan\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class HafazanSessionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'mission_id' => $this->mission_id,
            'surah_id' => $this->surah_id,
            'start_ayah' => $this->start_ayah,
            'end_ayah' => $this->end_ayah,
            'status' => $this->status,
            'duration_seconds' => $this->duration_seconds,
            'repetitions' => $this->repetitions,
            'accuracy_score' => $this->accuracy_score === null ? null : (float) $this->accuracy_score,
            'mistakes_count' => $this->mistakes_count,
            'xp_earned' => $this->xp_earned,
            'started_at' => $this->started_at,
            'completed_at' => $this->completed_at,
            'surah' => new SurahResource($this->whenLoaded('surah')),
            'attempts' => HafazanAttemptResource::collection($this->whenLoaded('attempts')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
