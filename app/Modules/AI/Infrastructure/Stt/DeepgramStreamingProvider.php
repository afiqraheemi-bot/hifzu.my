<?php

namespace App\Modules\AI\Infrastructure\Stt;

use App\Modules\AI\Application\Contracts\StreamingSttProvider;
use App\Modules\AI\Application\Data\LiveSttCredential;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use Illuminate\Http\Client\Factory as HttpFactory;
use Illuminate\Support\Facades\Log;

/**
 * Deepgram implementation of StreamingSttProvider.
 *
 * Issues a per-session temporary JWT via Deepgram's Auth Grant API, then
 * returns a pre-built WebSocket URL for the mobile client. The master API key
 * never leaves the server.
 */
class DeepgramStreamingProvider implements StreamingSttProvider
{
    /** PCM 16-bit little-endian, mono, 16kHz — matches SpeechAudioStreamer. */
    private const ENCODING = 'linear16';

    private const SAMPLE_RATE = 16000;

    private const CHANNELS = 1;

    private const MIN_TTL_SECONDS = 1;

    private const MAX_TTL_SECONDS = 3600;

    public function __construct(
        private readonly HttpFactory $http,
    ) {}

    public function createSessionCredential(): LiveSttCredential
    {
        $apiKey = $this->resolvedApiKey();
        $ttl = $this->resolvedTtlSeconds();

        $response = $this->http
            ->withHeader('Authorization', 'Token '.$apiKey)
            ->withHeader('Content-Type', 'application/json')
            ->post($this->authGrantEndpoint(), [
                'ttl_seconds' => $ttl,
            ]);

        if ($response->failed()) {
            Log::error('Deepgram auth grant failed', [
                'status' => $response->status(),
                'body'   => substr($response->body(), 0, 500),
            ]);

            throw new SttProviderUnavailableException(
                'Deepgram streaming token request failed (HTTP '.$response->status().').'
            );
        }

        $payload = $response->json();
        $token = $payload['access_token'] ?? null;

        if (! is_string($token) || trim($token) === '') {
            throw new SttProviderUnavailableException(
                'Deepgram auth grant response did not contain an access token.'
            );
        }

        $expiresIn = isset($payload['expires_in'])
            ? max(1, (int) floor((float) $payload['expires_in']))
            : $ttl;
        $wsUrl     = $this->buildWsUrl();
        $expiresAt = new \DateTimeImmutable("+{$expiresIn} seconds");

        Log::info('Deepgram streaming token issued', [
            'provider'   => $this->providerName(),
            'expires_at' => $expiresAt->format(\DateTimeInterface::ATOM),
            'ttl_seconds' => $expiresIn,
        ]);

        return new LiveSttCredential(
            wsUrl:     $wsUrl,
            token:     trim($token),
            authorizationType: 'bearer',
            expiresAt: $expiresAt,
            provider:  $this->providerName(),
            config: [
                'encoding'    => self::ENCODING,
                'sample_rate' => self::SAMPLE_RATE,
                'channels'    => self::CHANNELS,
                'authorization_header' => 'Authorization: Bearer <token>',
            ],
        );
    }

    public function providerName(): string
    {
        return 'deepgram';
    }

    private function buildWsUrl(): string
    {
        $params = http_build_query([
            'model'            => config('stt.deepgram.model', 'nova-3'),
            'language'         => config('stt.deepgram.language', 'ar'),
            'encoding'         => self::ENCODING,
            'sample_rate'      => self::SAMPLE_RATE,
            'channels'         => self::CHANNELS,
            'punctuate'        => 'false',
            'smart_format'     => 'false',
            'diarize'          => 'false',
            'words'            => 'true',
            'interim_results'  => 'true',
        ]);

        return rtrim($this->streamingEndpoint(), '?').'?' . $params;
    }

    private function resolvedApiKey(): string
    {
        $key = config('stt.deepgram.api_key');
        if (! is_string($key) || trim($key) === '') {
            throw new SttProviderUnavailableException('Deepgram API key is not configured.');
        }

        return trim($key);
    }

    private function resolvedTtlSeconds(): int
    {
        $ttl = (int) config('stt.deepgram.live_ttl_seconds', 60);

        return max(self::MIN_TTL_SECONDS, min(self::MAX_TTL_SECONDS, $ttl));
    }

    private function authGrantEndpoint(): string
    {
        $endpoint = config('stt.deepgram.auth_grant_endpoint', 'https://api.deepgram.com/v1/auth/grant');

        return is_string($endpoint) && trim($endpoint) !== ''
            ? trim($endpoint)
            : 'https://api.deepgram.com/v1/auth/grant';
    }

    private function streamingEndpoint(): string
    {
        $endpoint = config('stt.deepgram.streaming_endpoint', 'wss://api.deepgram.com/v1/listen');

        return is_string($endpoint) && trim($endpoint) !== ''
            ? trim($endpoint)
            : 'wss://api.deepgram.com/v1/listen';
    }
}
