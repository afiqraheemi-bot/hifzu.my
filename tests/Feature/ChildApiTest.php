<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ChildApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_manage_their_child_profiles(): void
    {
        $parent = User::factory()->create();
        Sanctum::actingAs($parent);

        $created = $this->postJson('/api/v1/children', [
            'name' => 'Aisyah',
            'date_of_birth' => '2018-05-10',
            'gender' => 'female',
            'learning_level' => 'beginner',
        ])->assertCreated()->assertJsonPath('data.name', 'Aisyah');

        $childId = $created->json('data.id');

        $this->getJson('/api/v1/children')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson("/api/v1/children/$childId")
            ->assertOk()
            ->assertJsonPath('data.user_id', $parent->id);

        $this->patchJson("/api/v1/children/$childId", ['name' => 'Aisyah Hana'])
            ->assertOk()
            ->assertJsonPath('data.name', 'Aisyah Hana');

        $this->deleteJson("/api/v1/children/$childId")->assertNoContent();
        $this->assertSoftDeleted('children', ['id' => $childId, 'deleted_by' => $parent->id]);
    }

    public function test_parent_can_upload_a_child_avatar(): void
    {
        Storage::fake('public');

        $parent = User::factory()->create();
        $child = Child::query()->create([
            'user_id' => $parent->id,
            'name' => 'Aisyah',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        Sanctum::actingAs($parent);

        $response = $this->postJson("/api/v1/children/$child->id/avatar", [
            'avatar' => UploadedFile::fake()->image('avatar.jpg'),
        ])->assertOk();

        $avatarUrl = $response->json('data.avatar_url');
        $this->assertNotNull($avatarUrl);
        Storage::disk('public')->assertExists('avatars/'.basename($avatarUrl));
    }

    public function test_parent_cannot_access_another_parents_child(): void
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

        $this->getJson("/api/v1/children/$child->id")->assertNotFound();
        $this->patchJson("/api/v1/children/$child->id", ['name' => 'Changed'])->assertNotFound();
        $this->deleteJson("/api/v1/children/$child->id")->assertNotFound();
    }
}
