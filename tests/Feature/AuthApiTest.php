<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_register_and_receive_a_token(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Afiq Rahim',
            'email' => 'PARENT@example.com',
            'phone' => '+60123456789',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('data.user.email', 'parent@example.com')
            ->assertJsonPath('data.user.role', 'parent')
            ->assertJsonPath('data.token_type', 'Bearer')
            ->assertJsonStructure(['data' => ['user', 'token', 'token_type']]);

        $this->assertDatabaseHas('users', [
            'email' => 'parent@example.com',
            'role' => 'parent',
            'status' => 'active',
        ]);
        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_parent_can_login_read_profile_and_logout(): void
    {
        $user = User::factory()->create(['email' => 'parent@example.com']);

        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'password',
            'device_name' => 'Android',
        ])->assertOk();

        $token = $login->json('data.token');

        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.id', $user->id);

        $this->withToken($token)
            ->postJson('/api/v1/auth/logout')
            ->assertNoContent();

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_invalid_credentials_are_rejected(): void
    {
        User::factory()->create(['email' => 'parent@example.com']);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'wrong-password',
            'device_name' => 'Android',
        ])->assertUnprocessable()->assertJsonValidationErrors('email');
    }

    public function test_a_user_can_update_their_own_profile(): void
    {
        $user = User::factory()->create(['email' => 'parent@example.com', 'name' => 'Old Name']);
        Sanctum::actingAs($user);

        $this->patchJson('/api/v1/auth/me', [
            'name' => 'New Name',
            'phone' => '+60111222333',
        ])->assertOk()
            ->assertJsonPath('data.name', 'New Name')
            ->assertJsonPath('data.phone', '+60111222333');

        $this->assertDatabaseHas('users', [
            'id' => $user->id,
            'name' => 'New Name',
            'phone' => '+60111222333',
        ]);
    }

    public function test_a_user_cannot_update_their_email_to_one_already_taken(): void
    {
        User::factory()->create(['email' => 'taken@example.com']);
        $user = User::factory()->create(['email' => 'parent@example.com']);
        Sanctum::actingAs($user);

        $this->patchJson('/api/v1/auth/me', [
            'email' => 'taken@example.com',
        ])->assertUnprocessable()->assertJsonValidationErrors('email');
    }

    public function test_a_user_can_delete_their_own_account(): void
    {
        $user = User::factory()->create(['email' => 'parent@example.com']);

        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'password',
            'device_name' => 'Android',
        ])->assertOk();

        $token = $login->json('data.token');

        $this->withToken($token)->deleteJson('/api/v1/auth/me')->assertNoContent();

        $this->assertSoftDeleted('users', ['id' => $user->id, 'deleted_by' => $user->id]);
        $this->assertDatabaseCount('personal_access_tokens', 0);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'parent@example.com',
            'password' => 'password',
            'device_name' => 'Android',
        ])->assertUnprocessable()->assertJsonValidationErrors('email');
    }
}
