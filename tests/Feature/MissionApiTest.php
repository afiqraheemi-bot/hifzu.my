<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class MissionApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_select_and_read_the_active_mission(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        Sanctum::actingAs($parent);

        $created = $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => 'An-Nas Starter',
            'mission_type' => 'memorization',
            'target_sessions' => 3,
            'xp_reward' => 100,
            'due_date' => now()->addWeek()->toDateString(),
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 3,
                'sequence_order' => 1,
            ]],
        ])->assertCreated()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.target_ayahs', 3);

        $missionId = $created->json('data.id');

        $this->getJson("/api/v1/children/$child->id/missions/active")
            ->assertOk()
            ->assertJsonPath('data.id', $missionId)
            ->assertJsonPath('data.surahs.0.surah_id', $surah->id);

        $this->getJson("/api/v1/children/$child->id/missions")
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_selecting_a_new_mission_keeps_existing_missions_active(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        Sanctum::actingAs($parent);

        $payload = [
            'title' => 'First Mission',
            'mission_type' => 'memorization',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 2,
                'sequence_order' => 1,
            ]],
        ];

        $firstId = $this->postJson("/api/v1/children/$child->id/missions", $payload)
            ->assertCreated()->json('data.id');
        $secondId = $this->postJson("/api/v1/children/$child->id/missions", [
            ...$payload,
            'title' => 'Second Mission',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 3,
                'end_ayah' => 4,
                'sequence_order' => 1,
            ]],
        ])->assertCreated()->json('data.id');

        $this->assertDatabaseHas('missions', ['id' => $firstId, 'status' => 'active']);
        $this->assertDatabaseHas('missions', ['id' => $secondId, 'status' => 'active']);
        $this->assertDatabaseCount('missions', 2);

        $this->getJson("/api/v1/children/$child->id/missions")
            ->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_duplicate_and_overlapping_active_mission_ranges_are_rejected(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        $this->createMission($parent, $child, $surah, 'active');
        Sanctum::actingAs($parent);

        foreach ([[1, 2], [1, 1], [2, 3]] as [$start, $end]) {
            $this->postJson("/api/v1/children/$child->id/missions", [
                'title' => 'Duplicate Mission',
                'mission_type' => 'memorization',
                'surahs' => [[
                    'surah_id' => $surah->id,
                    'start_ayah' => $start,
                    'end_ayah' => $end,
                    'sequence_order' => 1,
                ]],
            ])->assertUnprocessable()
                ->assertJsonValidationErrors('surahs.0.start_ayah')
                ->assertJsonFragment([
                    'Surah ini telah ditambah atau telah dihafal.',
                ]);
        }

        $this->assertDatabaseCount('missions', 1);
    }

    public function test_fully_memorized_range_cannot_be_added_as_a_new_mission(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        Sanctum::actingAs($parent);
        $ayahs = collect(range(1, 2))->map(fn (int $number) => Ayah::query()->create([
            'surah_id' => $surah->id,
            'ayah_number' => $number,
            'juz_number' => 30,
            'text_uthmani' => "Ayah $number",
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]));
        foreach ($ayahs as $ayah) {
            MemorizationBank::query()->create([
                'child_id' => $child->id,
                'ayah_id' => $ayah->id,
                'memorization_status' => 'memorized',
                'created_by' => $parent->id,
                'updated_by' => $parent->id,
            ]);
        }

        $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => 'Already Memorized',
            'mission_type' => 'memorization',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 2,
                'sequence_order' => 1,
            ]],
        ])->assertUnprocessable()
            ->assertJsonValidationErrors('surahs.0.start_ayah')
            ->assertJsonFragment([
                'Surah ini telah ditambah atau telah dihafal.',
            ]);
    }

    public function test_partially_memorized_range_cannot_overlap_banked_ayahs(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        Sanctum::actingAs($parent);
        $ayah = Ayah::query()->create([
            'surah_id' => $surah->id,
            'ayah_number' => 2,
            'juz_number' => 30,
            'text_uthmani' => 'Ayah 2',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayah->id,
            'memorization_status' => 'memorized',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => 'Partially Memorized',
            'mission_type' => 'memorization',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 3,
                'sequence_order' => 1,
            ]],
        ])->assertUnprocessable()
            ->assertJsonValidationErrors('surahs.0.start_ayah')
            ->assertJsonFragment([
                'Surah ini telah ditambah atau telah dihafal.',
            ]);
    }

    public function test_surah_availability_marks_active_full_partial_and_available_surahs(): void
    {
        [$parent, $child, $activeSurah] = $this->missionContext();
        $this->createMission($parent, $child, $activeSurah, 'active');
        $fullSurah = Surah::query()->create([
            'surah_number' => 112,
            'name_arabic' => 'Al-Ikhlas',
            'name_transliteration' => 'Al-Ikhlas',
            'name_translation' => 'Sincerity',
            'revelation_type' => 'meccan',
            'ayah_count' => 2,
            'juz_start' => 30,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $partialSurah = Surah::query()->create([
            'surah_number' => 113,
            'name_arabic' => 'Al-Falaq',
            'name_transliteration' => 'Al-Falaq',
            'name_translation' => 'Daybreak',
            'revelation_type' => 'meccan',
            'ayah_count' => 3,
            'juz_start' => 30,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $availableSurah = Surah::query()->create([
            'surah_number' => 111,
            'name_arabic' => 'Al-Masad',
            'name_transliteration' => 'Al-Masad',
            'name_translation' => 'Palm Fiber',
            'revelation_type' => 'meccan',
            'ayah_count' => 5,
            'juz_start' => 30,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        foreach ([[$fullSurah, 1], [$fullSurah, 2], [$partialSurah, 1]] as [$surah, $number]) {
            $ayah = Ayah::query()->create([
                'surah_id' => $surah->id,
                'ayah_number' => $number,
                'juz_number' => 30,
                'text_uthmani' => "Ayah $number",
                'created_by' => $parent->id,
                'updated_by' => $parent->id,
            ]);
            MemorizationBank::query()->create([
                'child_id' => $child->id,
                'ayah_id' => $ayah->id,
                'memorization_status' => 'memorized',
                'created_by' => $parent->id,
                'updated_by' => $parent->id,
            ]);
        }

        Sanctum::actingAs($parent);
        $response = $this->getJson("/api/v1/children/$child->id/missions/surah-availability")
            ->assertOk();

        $items = collect($response->json('data'))->keyBy('id');
        $this->assertSame('active_mission', $items[$activeSurah->id]['availability_status']);
        $this->assertSame([['start_ayah' => 1, 'end_ayah' => 2]], $items[$activeSurah->id]['active_mission_ranges']);
        $this->assertSame('fully_memorized', $items[$fullSurah->id]['availability_status']);
        $this->assertSame([1, 2], $items[$fullSurah->id]['memorized_ayah_numbers']);
        $this->assertSame('partially_memorized', $items[$partialSurah->id]['availability_status']);
        $this->assertSame([1], $items[$partialSurah->id]['memorized_ayah_numbers']);
        $this->assertSame('available', $items[$availableSurah->id]['availability_status']);
    }

    public function test_mission_rejects_an_ayah_range_outside_the_surah(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        Sanctum::actingAs($parent);

        $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => 'Invalid Mission',
            'mission_type' => 'memorization',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 7,
                'sequence_order' => 1,
            ]],
        ])->assertUnprocessable()->assertJsonValidationErrors('surahs.0.end_ayah');
    }

    public function test_parent_can_start_a_pending_mission(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        $existing = $this->createMission($parent, $child, $surah, 'active');
        $mission = Mission::query()->create([
            'child_id' => $child->id,
            'title' => 'Pending Mission',
            'mission_type' => 'memorization',
            'status' => 'pending',
            'target_ayahs' => 2,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $mission->missionSurahs()->create([
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 2,
            'sequence_order' => 1,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        Sanctum::actingAs($parent);

        $this->postJson("/api/v1/children/$child->id/missions/$mission->id/start")
            ->assertOk()
            ->assertJsonPath('data.id', $mission->id)
            ->assertJsonPath('data.status', 'active');

        $this->assertDatabaseHas('missions', ['id' => $mission->id, 'status' => 'active']);
        $this->assertDatabaseHas('missions', ['id' => $existing->id, 'status' => 'active']);
    }

    public function test_parent_can_update_a_pending_mission(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        $mission = $this->createMission($parent, $child, $surah, 'pending');
        Sanctum::actingAs($parent);

        $this->patchJson("/api/v1/children/$child->id/missions/$mission->id", [
            'title' => 'Updated Title',
            'target_ayahs' => 5,
        ])->assertOk()
            ->assertJsonPath('data.title', 'Updated Title')
            ->assertJsonPath('data.target_ayahs', 5);

        $this->assertDatabaseHas('missions', [
            'id' => $mission->id,
            'title' => 'Updated Title',
            'target_ayahs' => 5,
        ]);
    }

    public function test_parent_can_cancel_an_active_mission(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        $mission = $this->createMission($parent, $child, $surah, 'active');
        Sanctum::actingAs($parent);

        $this->postJson("/api/v1/children/$child->id/missions/$mission->id/cancel")
            ->assertOk()
            ->assertJsonPath('data.status', 'cancelled');

        $this->assertDatabaseHas('missions', ['id' => $mission->id, 'status' => 'cancelled']);
    }

    public function test_a_cancelled_mission_cannot_be_updated_or_cancelled_again(): void
    {
        [$parent, $child, $surah] = $this->missionContext();
        $mission = $this->createMission($parent, $child, $surah, 'cancelled');
        Sanctum::actingAs($parent);

        $this->patchJson("/api/v1/children/$child->id/missions/$mission->id", [
            'title' => 'Should Not Update',
        ])->assertForbidden();

        $this->postJson("/api/v1/children/$child->id/missions/$mission->id/cancel")
            ->assertForbidden();
    }

    public function test_parent_cannot_update_another_parents_child_mission(): void
    {
        [$owner, $child, $surah] = $this->missionContext();
        $mission = $this->createMission($owner, $child, $surah, 'active');

        $otherParent = User::factory()->create();
        Sanctum::actingAs($otherParent);

        $this->patchJson("/api/v1/children/$child->id/missions/$mission->id", [
            'title' => 'Hijacked Title',
        ])->assertForbidden();
    }

    public function test_parent_cannot_select_a_mission_for_another_parents_child(): void
    {
        [$owner, $child, $surah] = $this->missionContext();
        $otherParent = User::factory()->create();
        Sanctum::actingAs($otherParent);

        $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => 'Unauthorized Mission',
            'mission_type' => 'memorization',
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 2,
                'sequence_order' => 1,
            ]],
        ])->assertNotFound();

        $this->assertDatabaseMissing('missions', ['child_id' => $child->id]);
        $this->assertNotEquals($owner->id, $otherParent->id);
    }

    private function createMission(User $parent, Child $child, Surah $surah, string $status): Mission
    {
        $mission = Mission::query()->create([
            'child_id' => $child->id,
            'title' => 'Test Mission',
            'mission_type' => 'memorization',
            'status' => $status,
            'target_ayahs' => 2,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $mission->missionSurahs()->create([
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 2,
            'sequence_order' => 1,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        return $mission;
    }

    private function missionContext(): array
    {
        $parent = User::factory()->create();
        $child = Child::query()->create([
            'user_id' => $parent->id,
            'name' => 'Aisyah',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $surah = Surah::query()->create([
            'surah_number' => 114,
            'name_arabic' => 'An-Nas',
            'name_transliteration' => 'An-Nas',
            'name_translation' => 'Mankind',
            'revelation_type' => 'meccan',
            'ayah_count' => 6,
            'juz_start' => 30,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        return [$parent, $child, $surah];
    }
}
