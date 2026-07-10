<?php

namespace App\Modules\AI\Application\Contracts;

use App\Modules\AI\Application\Data\LiveSttCredential;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;

/**
 * Vendor-agnostic contract for streaming STT session management.
 *
 * The application layer interacts only with this interface. Concrete
 * implementations (Deepgram, Tarteel, Whisper, Azure, OpenAI, Google) are
 * resolved by the service container and must never leak into domain or
 * application code.
 */
interface StreamingSttProvider
{
    /**
     * Issue a short-lived credential allowing the mobile client to open a
     * direct streaming STT WebSocket connection.
     *
     * Implementations MUST:
     *  - Use temporary, per-session credentials (never the master API key)
     *  - Set the minimum required provider permissions for live voice APIs
     *  - Set a short TTL suitable for client-side connection setup
     *  - Return the pre-built WebSocket URL with provider-specific parameters
     *    (model, language, encoding, sample_rate, etc.)
     *
     * @throws SttProviderUnavailableException
     */
    public function createSessionCredential(array $options = []): LiveSttCredential;

    /**
     * Human-readable provider identifier for observability.
     *
     * @return string e.g. 'deepgram', 'tarteel', 'whisper'
     */
    public function providerName(): string;
}
