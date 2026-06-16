<?php

namespace App\Modules\Mission\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MissionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'title' => $this->title,
            'description' => $this->description,
            'mission_type' => $this->mission_type,
            'status' => $this->status,
            'target_sessions' => $this->target_sessions,
            'target_ayahs' => $this->target_ayahs,
            'xp_reward' => $this->xp_reward,
            'start_date' => $this->start_date?->toDateString(),
            'due_date' => $this->due_date?->toDateString(),
            'completed_at' => $this->completed_at,
            'surahs' => $this->whenLoaded('missionSurahs', fn () => $this->missionSurahs->map(fn ($item) => [
                'id' => $item->id,
                'surah_id' => $item->surah_id,
                'start_ayah' => $item->start_ayah,
                'end_ayah' => $item->end_ayah,
                'sequence_order' => $item->sequence_order,
                'surah' => $item->relationLoaded('surah') ? [
                    'id' => $item->surah->id,
                    'surah_number' => $item->surah->surah_number,
                    'name_arabic' => $item->surah->name_arabic,
                    'name_transliteration' => $item->surah->name_transliteration,
                    'ayah_count' => $item->surah->ayah_count,
                ] : null,
            ])),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
