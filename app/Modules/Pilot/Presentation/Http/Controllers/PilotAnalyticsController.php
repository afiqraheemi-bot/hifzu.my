<?php

namespace App\Modules\Pilot\Presentation\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class PilotAnalyticsController
{
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'event' => ['required', 'string', 'max:80'],
            'properties' => ['sometimes', 'nullable', 'array'],
        ]);

        Log::info('pilot.event', [
            'event' => $validated['event'],
            'properties' => $validated['properties'] ?? [],
            'user_id' => $request->user()?->id,
            'ip' => $request->ip(),
        ]);

        return response()->json(null, 204);
    }
}
