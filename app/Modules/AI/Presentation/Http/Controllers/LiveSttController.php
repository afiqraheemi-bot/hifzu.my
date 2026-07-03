<?php

namespace App\Modules\AI\Presentation\Http\Controllers;

use App\Modules\AI\Application\Contracts\StreamingSttProvider;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\Log;

/**
 * Issues short-lived streaming STT session credentials to authenticated
 * mobile clients.
 *
 * The client opens a direct WebSocket to the STT provider using the returned
 * token. The master API key never leaves this server.
 */
class LiveSttController extends Controller
{
    public function __construct(
        private readonly StreamingSttProvider $provider,
    ) {}

    /**
     * POST /api/v1/ai/stt/live-session
     *
     * Returns a LiveSttCredential JSON that the client uses to open a
     * streaming WebSocket connection directly to the STT provider.
     *
     * Rate-limited by the 'ai' throttle group (shared with recitation assess).
     */
    public function createSession(Request $request): JsonResponse
    {
        try {
            $credential = $this->provider->createSessionCredential();

            Log::info('Live STT session created', [
                'user_id'   => $request->user()?->id,
                'provider'  => $credential->provider,
                'expires_at' => $credential->expiresAt->format(\DateTimeInterface::ATOM),
            ]);

            return response()->json($credential->toArray(), 201);
        } catch (SttProviderUnavailableException $e) {
            Log::error('Live STT session creation failed', [
                'user_id' => $request->user()?->id,
                'error'   => $e->getMessage(),
            ]);

            return response()->json([
                'message' => 'Streaming STT service is temporarily unavailable.',
            ], 503);
        }
    }
}
