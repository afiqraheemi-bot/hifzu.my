<?php

namespace App\Modules\Hafazan\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AyahResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'surah_id' => $this->surah_id,
            'ayah_number' => $this->ayah_number,
            'juz_number' => $this->juz_number,
            'page_number' => $this->page_number,
            'text_uthmani' => $this->text_uthmani,
            'text_translation' => $this->text_translation,
            'audio_url' => $this->audio_url,
        ];
    }
}
