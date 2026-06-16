<?php

namespace App\Modules\Hafazan\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class HafazanAttemptResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'ayah_id' => $this->ayah_id,
            'attempt_number' => $this->attempt_number,
            'attempt_type' => $this->attempt_type,
            'result' => $this->result,
            'accuracy_score' => $this->accuracy_score === null ? null : (float) $this->accuracy_score,
            'mistakes_count' => $this->mistakes_count,
            'repetitions' => $this->repetitions,
            'duration_seconds' => $this->duration_seconds,
            'attempted_at' => $this->attempted_at,
            'ayah' => new AyahResource($this->whenLoaded('ayah')),
        ];
    }
}
