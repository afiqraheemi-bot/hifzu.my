<?php

namespace App\Modules\AI\Application\Data;

/**
 * Short-lived credential returned to the mobile client for a single
 * streaming STT session.
 *
 * The client opens a WebSocket to $wsUrl using $token as the Authorization
 * credential. Neither field ever contains the master API key.
 */
final readonly class LiveSttCredential
{
    public function __construct(
        /** Pre-built WebSocket URL including model/language/encoding params. */
        public string $wsUrl,
        /** Per-session temporary token (not the master key). */
        public string $token,
        /** Authorization scheme for clients that can set WebSocket headers. */
        public string $authorizationType,
        /** Wall-clock expiry — client must not use after this time. */
        public \DateTimeImmutable $expiresAt,
        /** Provider identifier for client-side logging. */
        public string $provider,
        /**
         * Provider-specific hints the client should apply when connecting.
         * e.g. ['encoding' => 'linear16', 'sample_rate' => 16000]
         */
        public array $config = [],
    ) {}

    public function isExpired(): bool
    {
        return $this->expiresAt <= new \DateTimeImmutable();
    }

    public function toArray(): array
    {
        return [
            'ws_url'             => $this->wsUrl,
            'token'              => $this->token,
            'authorization_type' => $this->authorizationType,
            'expires_at'         => $this->expiresAt->format(\DateTimeInterface::ATOM),
            'provider'           => $this->provider,
            'config'             => $this->config,
        ];
    }
}
