<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use App\Modules\Mission\Infrastructure\Models\Mission;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class MurajaahApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_due_endpoint_returns_only_entries_due_for_revision(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
            'next_revision_at' => now()->subDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[1]->id,
            'memorization_status' => 'memorized',
            'next_revision_at' => now()->addDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/murajaah/due")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.ayah_id', $ayahs[0]->id);
    }

    public function test_due_endpoint_excludes_entries_scheduled_later_today(): void
    {
        [$parent, $child, , $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
            'next_revision_at' => now()->addHour(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/murajaah/due")
            ->assertOk()
            ->assertJsonCount(0, 'data');
    }

    public function test_parent_can_schedule_a_revision_session(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        $this->postJson("/api/v1/children/$child->id/murajaah/sessions", [
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'murajaah_type' => 'manual',
        ])->assertCreated()
            ->assertJsonPath('data.status', 'scheduled')
            ->assertJsonPath('data.murajaah_type', 'manual')
            ->assertJsonPath('data.child_id', $child->id);

        $this->assertDatabaseCount('murajaah_sessions', 1);
    }

    public function test_parent_can_list_revision_sessions_for_their_child(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'scheduled',
            'murajaah_type' => 'scheduled',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/murajaah/sessions")
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_parent_can_complete_a_revision_session_and_recompute_schedule(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
            'ease_factor' => 2.5,
            'repetition_count' => 1,
            'interval_days' => 1,
            'successful_recalls' => 1,
            'failed_recalls' => 0,
            'next_revision_at' => now()->subDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $session = MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'in_progress',
            'murajaah_type' => 'scheduled',
            'started_at' => now(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->postJson("/api/v1/murajaah/sessions/$session->id/complete", [
            'duration_seconds' => 120,
            'attempts' => [
                ['ayah_id' => $ayahs[0]->id, 'recalled' => true, 'repetitions' => 2, 'mistakes_count' => 0],
                ['ayah_id' => $ayahs[1]->id, 'recalled' => true, 'repetitions' => 1, 'mistakes_count' => 1],
                ['ayah_id' => $ayahs[2]->id, 'recalled' => false, 'repetitions' => 3, 'mistakes_count' => 2],
            ],
        ])->assertOk()
            ->assertJsonPath('data.status', 'completed')
            ->assertJsonPath('data.xp_earned', 10)
            ->assertJsonPath('data.mistakes_count', 3);

        $this->assertDatabaseCount('memorization_bank', 3);

        $first = MemorizationBank::query()->where('ayah_id', $ayahs[0]->id)->first();
        $this->assertSame(2, $first->repetition_count);
        $this->assertSame(6, $first->interval_days);
        $this->assertSame('memorized', $first->memorization_status);

        $third = MemorizationBank::query()->where('ayah_id', $ayahs[2]->id)->first();
        $this->assertSame(0, $third->repetition_count);
        $this->assertSame(1, $third->interval_days);
        $this->assertSame(1, $third->failed_recalls);

        $child->refresh();
        $this->assertSame(10, $child->total_xp);
        $this->assertSame(1, $child->current_streak);
    }

    public function test_murajaah_completes_the_active_mission_when_its_last_ayah_becomes_memorized(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        $mission = Mission::query()->create([
            'child_id' => $child->id,
            'title' => 'Complete Ayah 1',
            'mission_type' => 'memorization',
            'status' => 'active',
            'target_ayahs' => 1,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $mission->missionSurahs()->create([
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 1,
            'sequence_order' => 1,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'learning',
            'ease_factor' => 2.5,
            'repetition_count' => 1,
            'interval_days' => 1,
            'successful_recalls' => 1,
            'next_revision_at' => now()->subMinute(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $session = MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'in_progress',
            'murajaah_type' => 'scheduled',
            'started_at' => now(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->postJson("/api/v1/murajaah/sessions/$session->id/complete", [
            'duration_seconds' => 90,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 1,
                'mistakes_count' => 0,
            ])->all(),
        ])->assertOk();

        $this->assertDatabaseHas('memorization_bank', [
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
        ]);
        $this->assertDatabaseHas('missions', [
            'id' => $mission->id,
            'status' => 'completed',
        ]);
        $this->assertNotNull($mission->refresh()->completed_at);
        $this->getJson("/api/v1/children/$child->id/missions/active")->assertNotFound();
    }

    public function test_unfinished_session_can_be_updated_and_deleted(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        $session = MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'scheduled',
            'murajaah_type' => 'scheduled',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->patchJson("/api/v1/murajaah/sessions/$session->id", [
            'status' => 'in_progress',
        ])->assertOk()->assertJsonPath('data.status', 'in_progress');

        $this->deleteJson("/api/v1/murajaah/sessions/$session->id")->assertNoContent();
        $this->assertSoftDeleted('murajaah_sessions', ['id' => $session->id]);
    }

    public function test_completed_session_cannot_be_updated_or_deleted(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();
        Sanctum::actingAs($parent);

        $session = MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'completed',
            'murajaah_type' => 'scheduled',
            'started_at' => now(),
            'completed_at' => now(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->patchJson("/api/v1/murajaah/sessions/$session->id", ['status' => 'abandoned'])
            ->assertStatus(409);
        $this->deleteJson("/api/v1/murajaah/sessions/$session->id")->assertStatus(409);
    }

    public function test_parent_cannot_access_another_parents_revision_session(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->revisionContext();

        $session = MurajaahSession::query()->create([
            'child_id' => $child->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'scheduled',
            'murajaah_type' => 'scheduled',
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        Sanctum::actingAs(User::factory()->create());

        $this->getJson("/api/v1/murajaah/sessions/$session->id")->assertForbidden();
    }

    private function revisionContext(): array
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
            'name_arabic' => 'الناس',
            'name_transliteration' => 'An-Nas',
            'name_translation' => 'Mankind',
            'revelation_type' => 'meccan',
            'ayah_count' => 3,
            'juz_start' => 30,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $ayahs = collect(range(1, 3))->map(fn (int $number) => Ayah::query()->create([
            'surah_id' => $surah->id,
            'ayah_number' => $number,
            'juz_number' => 30,
            'text_uthmani' => "Ayah $number",
            'text_translation' => "Translation $number",
            'audio_url' => "https://example.com/$number.mp3",
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]));

        return [$parent, $child, $surah, $ayahs];
    }
}
