<?php

namespace App\Modules\Child\Presentation\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ChildResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'account_user_id' => $this->account_user_id,
            'account_type' => $this->account_type,
            'name' => $this->name,
            'date_of_birth' => $this->date_of_birth?->toDateString(),
            'gender' => $this->gender,
            'avatar_url' => $this->avatar_url,
            'learning_level' => $this->learning_level,
            'total_xp' => $this->total_xp,
            'current_streak' => $this->current_streak,
            'longest_streak' => $this->longest_streak,
            'last_activity_date' => $this->last_activity_date?->toDateString(),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
