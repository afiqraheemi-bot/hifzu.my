<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ConvertChildToStudentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_parent_can_convert_their_child_to_a_student_account(): void
    {
        $parent = User::factory()->create();
        $child = Child::query()->create([
            'user_id' => $parent->id,
            'name' => 'Aisyah',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        Sanctum::actingAs($parent);

        $response = $this->postJson("/api/v1/children/$child->id/convert-to-student", [
            'email' => 'aisyah@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
            'account_type' => 'teen',
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('data.user.email', 'aisyah@example.com')
            ->assertJsonPath('data.user.role', 'student')
            ->assertJsonPath('data.child.account_type', 'teen')
            ->assertJsonPath('data.child.user_id', $parent->id);

        $studentUserId = $response->json('data.user.id');

        $this->assertDatabaseHas('children', [
            'id' => $child->id,
            'user_id' => $parent->id,
            'account_user_id' => $studentUserId,
            'account_type' => 'teen',
        ]);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'aisyah@example.com',
            'password' => 'password123',
            'device_name' => 'Android',
        ])->assertOk()->assertJsonPath('data.user.role', 'student');
    }

    public function test_a_child_already_converted_cannot_be_converted_again(): void
    {
        $parent = User::factory()->create();
        $studentUser = User::factory()->create(['role' => 'student']);
        $child = Child::query()->create([
            'user_id' => $parent->id,
            'account_user_id' => $studentUser->id,
            'account_type' => 'teen',
            'name' => 'Aisyah',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        Sanctum::actingAs($parent);

        $this->postJson("/api/v1/children/$child->id/convert-to-student", [
            'email' => 'another@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
            'account_type' => 'teen',
        ])->assertUnprocessable()->assertJsonValidationErrors('child');
    }

    public function test_a_parent_cannot_convert_another_parents_child(): void
    {
        $owner = User::factory()->create();
        $otherParent = User::factory()->create();
        $child = Child::query()->create([
            'user_id' => $owner->id,
            'name' => 'Maryam',
            'created_by' => $owner->id,
            'updated_by' => $owner->id,
        ]);

        Sanctum::actingAs($otherParent);

        $this->postJson("/api/v1/children/$child->id/convert-to-student", [
            'email' => 'maryam@example.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
            'account_type' => 'teen',
        ])->assertNotFound();
    }
}
