<?php

namespace Tests\Feature;

use App\Modules\AI\Application\Contracts\StreamingSttProvider;
use App\Modules\AI\Application\Data\LiveSttCredential;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class LiveSttSessionApiTest extends TestCase
{
    use RefreshDatabase;

    // ── Authenticated access ──────────────────────────────────────────────────

    public function test_authenticated_user_receives_credential(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->bindFakeProvider();

        $response = $this->postJson('/api/v1/ai/stt/live-session');

        $response->assertCreated()
            ->assertJsonStructure(['ws_url', 'token', 'authorization_type', 'expires_at', 'provider', 'config'])
            ->assertJsonPath('provider', 'deepgram')
            ->assertJsonPath('authorization_type', 'bearer')
            ->assertJsonPath('token', 'test-temp-key-abc');
    }

    public function test_unversioned_live_session_endpoint_is_not_available(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->bindFakeProvider();

        $this->postJson('/ai/stt/live-session')
            ->assertNotFound();
    }

    public function test_ws_url_is_non_empty_string(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->bindFakeProvider();

        $response = $this->postJson('/api/v1/ai/stt/live-session');

        $wsUrl = $response->json('ws_url');
        $this->assertIsString($wsUrl);
        $this->assertStringStartsWith('wss://', $wsUrl);
    }

    public function test_expires_at_is_future_iso8601(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->bindFakeProvider();

        $response = $this->postJson('/api/v1/ai/stt/live-session');

        $expiresAt = $response->json('expires_at');
        $this->assertNotEmpty($expiresAt);
        $parsed = \DateTimeImmutable::createFromFormat(\DateTimeInterface::ATOM, $expiresAt);
        $this->assertNotFalse($parsed, 'expires_at must be a valid ISO 8601 timestamp');
        $this->assertGreaterThan(new \DateTimeImmutable, $parsed, 'expires_at must be in the future');
    }

    public function test_config_contains_encoding_and_sample_rate(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->bindFakeProvider();

        $response = $this->postJson('/api/v1/ai/stt/live-session');

        $config = $response->json('config');
        $this->assertIsArray($config);
        $this->assertArrayHasKey('encoding', $config);
        $this->assertArrayHasKey('sample_rate', $config);
    }

    // ── Unauthenticated access ────────────────────────────────────────────────

    public function test_unauthenticated_request_is_rejected(): void
    {
        $this->postJson('/api/v1/ai/stt/live-session')
            ->assertUnauthorized();
    }

    // ── Provider failure ─────────────────────────────────────────────────────

    public function test_provider_failure_returns_503(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(StreamingSttProvider::class, function () {
            return new class implements StreamingSttProvider
            {
                public function createSessionCredential(array $options = []): LiveSttCredential
                {
                    throw new SttProviderUnavailableException('Deepgram is down.');
                }

                public function providerName(): string
                {
                    return 'test';
                }
            };
        });

        $this->postJson('/api/v1/ai/stt/live-session')
            ->assertServiceUnavailable()
            ->assertJsonPath('message', 'Streaming STT service is temporarily unavailable.');
    }

    // ── DeepgramStreamingProvider unit-level (Http::fake) ────────────────────

    public function test_deepgram_provider_calls_auth_grant_api(): void
    {
        Sanctum::actingAs(User::factory()->create());

        config([
            'stt.deepgram.api_key' => 'master-key-xyz',
            'stt.deepgram.auth_grant_endpoint' => 'https://api.deepgram.com/v1/auth/grant',
            'stt.deepgram.live_ttl_seconds' => 45,
            'stt.deepgram.alternatives' => 3,
            'stt.streaming_provider' => 'deepgram',
        ]);

        Http::fake([
            'https://api.deepgram.com/v1/auth/grant' => Http::response([
                'access_token' => 'temp-jwt-generated',
                'expires_in' => 45,
            ], 200),
        ]);

        $response = $this->postJson('/api/v1/ai/stt/live-session');

        $response->assertCreated()
            ->assertJsonPath('token', 'temp-jwt-generated')
            ->assertJsonPath('provider', 'deepgram')
            ->assertJsonPath('authorization_type', 'bearer')
            ->assertJsonPath('config.encoding', 'linear16')
            ->assertJsonPath('config.sample_rate', 16000)
            ->assertJsonPath('config.alternatives', 3)
            ->assertJsonPath('config.authorization_header', 'Authorization: Bearer <token>');

        $this->assertNotSame('master-key-xyz', $response->json('token'));
        $this->assertStringContainsString('alternatives=3', $response->json('ws_url'));

        Http::assertSent(function ($request) {
            return $request->url() === 'https://api.deepgram.com/v1/auth/grant'
                && $request->hasHeader('Authorization', 'Token master-key-xyz')
                && $request['ttl_seconds'] === 45;
        });
    }

    public function test_deepgram_provider_uses_requested_live_sample_rate(): void
    {
        Sanctum::actingAs(User::factory()->create());

        config([
            'stt.deepgram.api_key' => 'master-key-xyz',
            'stt.deepgram.auth_grant_endpoint' => 'https://api.deepgram.com/v1/auth/grant',
            'stt.deepgram.alternatives' => 3,
            'stt.streaming_provider' => 'deepgram',
        ]);

        Http::fake([
            'https://api.deepgram.com/v1/auth/grant' => Http::response([
                'access_token' => 'temp-jwt-generated',
                'expires_in' => 45,
            ], 200),
        ]);

        $response = $this->postJson('/api/v1/ai/stt/live-session', [
            'sample_rate' => 48000,
            'channels' => 1,
            'encoding' => 'linear16',
        ]);

        $response->assertCreated()
            ->assertJsonPath('config.encoding', 'linear16')
            ->assertJsonPath('config.sample_rate', 48000)
            ->assertJsonPath('config.channels', 1)
            ->assertJsonPath('config.alternatives', 3);

        $this->assertStringContainsString('sample_rate=48000', $response->json('ws_url'));
        $this->assertStringContainsString('encoding=linear16', $response->json('ws_url'));
    }

    public function test_deepgram_provider_returns_503_when_auth_grant_fails(): void
    {
        Sanctum::actingAs(User::factory()->create());

        config([
            'stt.deepgram.api_key' => 'master-key-xyz',
            'stt.deepgram.auth_grant_endpoint' => 'https://api.deepgram.com/v1/auth/grant',
            'stt.streaming_provider' => 'deepgram',
        ]);

        Http::fake([
            'https://api.deepgram.com/v1/auth/grant' => Http::response(
                ['error' => 'Unauthorized'],
                401
            ),
        ]);

        $this->postJson('/api/v1/ai/stt/live-session')
            ->assertServiceUnavailable();
    }

    public function test_deepgram_provider_fails_without_api_key(): void
    {
        Sanctum::actingAs(User::factory()->create());

        config([
            'stt.deepgram.api_key' => '',
            'stt.streaming_provider' => 'deepgram',
        ]);

        $this->postJson('/api/v1/ai/stt/live-session')
            ->assertServiceUnavailable();
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private function bindFakeProvider(): void
    {
        $this->app->bind(StreamingSttProvider::class, function () {
            return new class implements StreamingSttProvider
            {
                public function createSessionCredential(array $options = []): LiveSttCredential
                {
                    return new LiveSttCredential(
                        wsUrl: 'wss://api.deepgram.com/v1/listen?model=nova-2',
                        token: 'test-temp-key-abc',
                        authorizationType: 'bearer',
                        expiresAt: new \DateTimeImmutable('+30 minutes'),
                        provider: 'deepgram',
                        config: [
                            'encoding' => 'linear16',
                            'sample_rate' => 16000,
                            'channels' => 1,
                        ],
                    );
                }

                public function providerName(): string
                {
                    return 'deepgram';
                }
            };
        });
    }
}
