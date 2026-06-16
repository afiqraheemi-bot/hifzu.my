<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Auth\Infrastructure\Notifications\ResetPasswordNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class PasswordResetApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_user_can_request_and_complete_a_password_reset(): void
    {
        Notification::fake();

        $user = User::factory()->create(['email' => 'parent@example.com']);

        $this->postJson('/api/v1/auth/forgot-password', [
            'email' => 'parent@example.com',
        ])->assertOk();

        $token = null;
        Notification::assertSentTo($user, ResetPasswordNotification::class, function ($notification) use (&$token) {
            $token = $notification->toMail($notification)->introLines[2];

            return true;
        });

        $this->assertNotNull($token);

        $this->postJson('/api/v1/auth/reset-password', [
            'token' => $token,
            'email' => 'parent@example.com',
            'password' => 'new-password123',
            'password_confirmation' => 'new-password123',
        ])->assertOk();

        $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'new-password123',
            'device_name' => 'Android',
        ])->assertOk();
    }

    public function test_forgot_password_does_not_reveal_whether_an_email_exists(): void
    {
        $this->postJson('/api/v1/auth/forgot-password', [
            'email' => 'unknown@example.com',
        ])->assertOk();
    }

    public function test_reset_password_rejects_an_invalid_token(): void
    {
        User::factory()->create(['email' => 'parent@example.com']);

        $this->postJson('/api/v1/auth/reset-password', [
            'token' => 'not-a-real-token',
            'email' => 'parent@example.com',
            'password' => 'new-password123',
            'password_confirmation' => 'new-password123',
        ])->assertUnprocessable()->assertJsonValidationErrors('email');
    }

    public function test_login_is_rate_limited_after_repeated_attempts(): void
    {
        User::factory()->create(['email' => 'parent@example.com']);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/v1/auth/login', [
                'email' => 'parent@example.com',
                'password' => 'wrong-password',
                'device_name' => 'Android',
            ])->assertUnprocessable();
        }

        $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'wrong-password',
            'device_name' => 'Android',
        ])->assertStatus(429);
    }
}
