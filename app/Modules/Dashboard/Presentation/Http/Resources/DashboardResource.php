<?php

namespace App\Modules\Dashboard\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DashboardResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'child_id' => $this->resource['child']->id,
            'memorized_verses' => $this->resource['memorized_verses'],
            'memorization' => $this->resource['memorization'],
            'streak' => $this->resource['streak'],
            'murajaah' => $this->resource['murajaah'],
            'mission_progress' => $this->resource['mission_progress'],
            'xp' => $this->resource['xp'],
        ];
    }
}
