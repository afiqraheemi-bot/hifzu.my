<?php

namespace App\Modules\Hafazan\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SurahResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'surah_number' => $this->surah_number,
            'name_arabic' => $this->name_arabic,
            'name_transliteration' => $this->name_transliteration,
            'name_translation' => $this->name_translation,
            'revelation_type' => $this->revelation_type,
            'ayah_count' => $this->ayah_count,
            'juz_start' => $this->juz_start,
        ];
    }
}
