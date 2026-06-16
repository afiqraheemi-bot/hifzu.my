<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StudentAuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_an_adult_can_register_as_a_student_and_receive_a_token(): void
    {
        $response = $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Aliya Student',
            'email' => 'ADULT@example.com',
            'phone' => '+60123456789',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
            'account_type' => 'adult',
            'date_of_birth' => '1995-01-01',
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('data.user.email', 'adult@example.com')
            ->assertJsonPath('data.user.role', 'student')
            ->assertJsonPath('data.token_type', 'Bearer')
            ->assertJsonStructure(['data' => ['user', 'token', 'token_type']]);

        $userId = $response->json('data.user.id');

        $this->assertDatabaseHas('users', [
            'id' => $userId,
            'email' => 'adult@example.com',
            'role' => 'student',
            'status' => 'active',
        ]);

        $this->assertDatabaseHas('children', [
            'account_user_id' => $userId,
            'user_id' => null,
            'account_type' => 'adult',
            'name' => 'Aliya Student',
        ]);
    }

    public function test_a_teen_can_register_as_a_student_without_a_guardian(): void
    {
        $response = $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Teen Student',
            'email' => 'teen@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'teen',
        ]);

        $response->assertCreated()->assertJsonPath('data.user.role', 'student');

        $userId = $response->json('data.user.id');

        $this->assertDatabaseHas('children', [
            'account_user_id' => $userId,
            'user_id' => null,
            'account_type' => 'teen',
        ]);
    }

    public function test_register_student_rejects_invalid_account_type(): void
    {
        $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Invalid Student',
            'email' => 'invalid@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'junior',
        ])->assertUnprocessable()->assertJsonValidationErrors('account_type');
    }

    public function test_a_registered_student_can_login(): void
    {
        $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Adult Student',
            'email' => 'login-student@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'adult',
        ])->assertCreated();

        $this->postJson('/api/v1/auth/login', [
            'email' => 'login-student@example.com',
            'password' => 'password123',
            'device_name' => 'Android',
        ])->assertOk()->assertJsonPath('data.user.role', 'student');
    }

    public function test_a_student_can_view_their_own_learner_profile(): void
    {
        $register = $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Self Managed',
            'email' => 'self@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'adult',
        ])->assertCreated();

        $token = $register->json('data.token');

        $me = $this->withToken($token)->getJson('/api/v1/auth/me')->assertOk();
        $learnerProfileId = $me->json('data.learner_profile_id');
        $this->assertNotNull($learnerProfileId);

        $this->withToken($token)
            ->getJson('/api/v1/children')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $learnerProfileId)
            ->assertJsonPath('data.0.account_type', 'adult');

        $this->withToken($token)
            ->getJson("/api/v1/children/$learnerProfileId")
            ->assertOk()
            ->assertJsonPath('data.account_type', 'adult');
    }

    public function test_a_student_cannot_access_another_students_learner_profile(): void
    {
        $owner = $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Owner Student',
            'email' => 'owner-student@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'adult',
        ])->assertCreated();

        $ownerLearnerProfileId = $owner->json('data.user.learner_profile_id');
        $this->assertNotNull($ownerLearnerProfileId);

        $other = $this->postJson('/api/v1/auth/register-student', [
            'name' => 'Other Student',
            'email' => 'other-student@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'Android',
            'account_type' => 'adult',
        ])->assertCreated();

        $this->withToken($other->json('data.token'))
            ->getJson("/api/v1/children/$ownerLearnerProfileId")
            ->assertNotFound();
    }
}
