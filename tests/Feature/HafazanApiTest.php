<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use App\Modules\Mission\Infrastructure\Models\Mission;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Collection;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class HafazanApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_guest_can_list_surahs(): void
    {
        [, , , $surah] = $this->learningContext();

        $this->getJson('/api/v1/surahs')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $surah->id);
    }

    public function test_guest_can_list_ayahs(): void
    {
        [, , , $surah, $ayahs] = $this->learningContext();

        $this->getJson("/api/v1/surahs/$surah->id/ayahs?from=2&to=3")
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $ayahs[1]->id)
            ->assertJsonPath('data.1.id', $ayahs[2]->id);
    }

    public function test_guest_cannot_create_hafazan_session(): void
    {
        [, $child, $mission, $surah] = $this->learningContext();

        $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
        ])->assertUnauthorized();

        $this->assertDatabaseCount('hafazan_sessions', 0);
    }

    public function test_parent_can_start_and_complete_a_hafazan_session(): void
    {
        [$parent, $child, $mission, $surah, $ayahs] = $this->learningContext();
        Sanctum::actingAs($parent);

        $started = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
        ])->assertCreated()
            ->assertJsonPath('data.status', 'in_progress');

        $sessionId = $started->json('data.id');

        $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 180,
            'attempts' => [
                ['ayah_id' => $ayahs[0]->id, 'recalled' => true, 'repetitions' => 3, 'mistakes_count' => 0],
                ['ayah_id' => $ayahs[1]->id, 'recalled' => false, 'repetitions' => 5, 'mistakes_count' => 2],
                ['ayah_id' => $ayahs[2]->id, 'recalled' => true, 'repetitions' => 4, 'mistakes_count' => 1],
            ],
        ])->assertOk()
            ->assertJsonPath('data.status', 'completed')
            ->assertJsonPath('data.duration_seconds', 180)
            ->assertJsonPath('data.repetitions', 12)
            ->assertJsonPath('data.mistakes_count', 3)
            ->assertJsonPath('data.xp_earned', 20)
            ->assertJsonPath('data.accuracy_score', 66.67)
            ->assertJsonCount(3, 'data.attempts');

        $this->assertDatabaseHas('hafazan_sessions', [
            'id' => $sessionId,
            'status' => 'completed',
            'xp_earned' => 20,
        ]);
        $this->assertDatabaseCount('hafazan_attempts', 3);
        $this->assertDatabaseCount('memorization_bank', 3);
        $this->assertDatabaseHas('memorization_bank', [
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'successful_recalls' => 1,
            'failed_recalls' => 0,
            'repetition_count' => 1,
            'interval_days' => 1,
        ]);
        $this->assertDatabaseHas('memorization_bank', [
            'child_id' => $child->id,
            'ayah_id' => $ayahs[1]->id,
            'memorization_status' => 'learning',
            'successful_recalls' => 0,
            'failed_recalls' => 1,
            'repetition_count' => 0,
            'interval_days' => 1,
        ]);

        $child->refresh();
        $this->assertSame(20, $child->total_xp);
        $this->assertSame(1, $child->current_streak);
        $this->assertSame(1, $child->longest_streak);
        $this->assertSame(now()->toDateString(), $child->last_activity_date->toDateString());
    }

    public function test_single_ayah_hafazan_completion_records_one_recall_due_tomorrow(): void
    {
        [$parent, $child, $mission, $surah, $ayahs] = $this->learningContext();
        Sanctum::actingAs($parent);

        $sessionId = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 1,
        ])->assertCreated()->json('data.id');

        $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 60,
            'attempts' => [[
                'ayah_id' => $ayahs[0]->id,
                'recalled' => true,
                'repetitions' => 3,
                'mistakes_count' => 0,
            ]],
        ])->assertOk();

        $this->assertInitialRecallSchedule($child->id, $ayahs->take(1));
    }

    public function test_multi_ayah_hafazan_completion_records_one_recall_per_ayah_due_tomorrow(): void
    {
        [$parent, $child, $mission, $surah, $ayahs] = $this->learningContext();
        Sanctum::actingAs($parent);

        $sessionId = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
        ])->assertCreated()->json('data.id');

        $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 120,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 3,
                'mistakes_count' => 0,
            ])->all(),
        ])->assertOk();

        $this->assertInitialRecallSchedule($child->id, $ayahs);
    }

    public function test_completed_custom_mission_ayahs_enter_the_due_murajaah_queue(): void
    {
        [$parent, $child, $existingMission, $surah, $ayahs] = $this->learningContext();
        $existingMission->update(['status' => 'cancelled']);
        Sanctum::actingAs($parent);

        $missionId = $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => "Misi $surah->name_transliteration",
            'mission_type' => 'memorization',
            'target_sessions' => $surah->ayah_count,
            'target_ayahs' => $surah->ayah_count,
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => $surah->ayah_count,
                'sequence_order' => 1,
            ]],
        ])->assertCreated()
            ->assertJsonPath('data.surahs.0.surah_id', $surah->id)
            ->json('data.id');

        $this->assertDatabaseHas('mission_surahs', [
            'mission_id' => $missionId,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => $surah->ayah_count,
        ]);

        $sessionId = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $missionId,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => $surah->ayah_count,
        ])->assertCreated()->json('data.id');

        $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 180,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 1,
                'mistakes_count' => 0,
            ])->all(),
        ])->assertOk();

        $this->assertDatabaseCount('memorization_bank', $surah->ayah_count);
        $bankEntries = MemorizationBank::query()
            ->where('child_id', $child->id)
            ->whereIn('ayah_id', $ayahs->pluck('id'))
            ->get();
        $this->assertCount($surah->ayah_count, $bankEntries);
        $this->assertInitialRecallSchedule($child->id, $ayahs);

        $this->getJson("/api/v1/children/$child->id/murajaah/due")
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->travel(1)->day();

        $response = $this->getJson("/api/v1/children/$child->id/murajaah/due")
            ->assertOk()
            ->assertJsonCount($surah->ayah_count, 'data')
            ->assertJsonPath('data.0.surah.id', $surah->id)
            ->assertJsonPath('data.0.surah.name_transliteration', $surah->name_transliteration);
        $this->assertEqualsCanonicalizing(
            $ayahs->pluck('id')->all(),
            collect($response->json('data'))->pluck('ayah_id')->all(),
        );
    }

    public function test_completing_a_missions_only_ayah_to_memorized_marks_the_mission_completed(): void
    {
        [$parent, $child, $originalMission, $surah, $ayahs] = $this->learningContext();
        $originalMission->missionSurahs()->update([
            'start_ayah' => 2,
            'end_ayah' => 3,
        ]);
        $originalMission->update(['target_ayahs' => 2]);
        Sanctum::actingAs($parent);

        $missionId = $this->postJson("/api/v1/children/$child->id/missions", [
            'title' => "Misi $surah->name_transliteration Ayah 1",
            'mission_type' => 'memorization',
            'target_sessions' => 1,
            'target_ayahs' => 1,
            'surahs' => [[
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 1,
                'sequence_order' => 1,
            ]],
        ])->assertCreated()->json('data.id');

        $completeAyahOne = function () use ($child, $missionId, $surah, $ayahs): void {
            $sessionId = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
                'mission_id' => $missionId,
                'surah_id' => $surah->id,
                'start_ayah' => 1,
                'end_ayah' => 1,
            ])->assertCreated()->json('data.id');

            $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
                'duration_seconds' => 60,
                'attempts' => [[
                    'ayah_id' => $ayahs[0]->id,
                    'recalled' => true,
                    'repetitions' => 3,
                    'mistakes_count' => 0,
                ]],
            ])->assertOk();
        };

        $completeAyahOne();

        $this->assertDatabaseHas('missions', ['id' => $missionId, 'status' => 'active']);
        $this->assertDatabaseHas('missions', ['id' => $originalMission->id, 'status' => 'active']);

        $completeAyahOne();

        $this->assertDatabaseHas('memorization_bank', [
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
        ]);
        $this->assertDatabaseHas('missions', ['id' => $missionId, 'status' => 'completed']);
        $this->assertNotNull(Mission::query()->find($missionId)->completed_at);

        $this->assertDatabaseHas('missions', [
            'id' => $originalMission->id,
            'status' => 'active',
        ]);
        $this->getJson("/api/v1/children/$child->id/missions")
            ->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_completion_requires_exactly_one_attempt_per_session_ayah(): void
    {
        [$parent, $child, $mission, $surah, $ayahs] = $this->learningContext();
        Sanctum::actingAs($parent);

        $sessionId = $this->postJson("/api/v1/children/$child->id/hafazan/sessions", [
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
        ])->assertCreated()->json('data.id');

        $this->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 60,
            'attempts' => [[
                'ayah_id' => $ayahs[0]->id,
                'recalled' => true,
                'repetitions' => 2,
            ]],
        ])->assertUnprocessable()->assertJsonValidationErrors('attempts');

        $this->assertDatabaseHas('hafazan_sessions', ['id' => $sessionId, 'status' => 'in_progress']);
        $this->assertDatabaseCount('hafazan_attempts', 0);
    }

    public function test_parent_cannot_read_or_complete_another_childs_session(): void
    {
        [$owner, $child, $mission, $surah, $ayahs] = $this->learningContext();
        $session = HafazanSession::query()->create([
            'child_id' => $child->id,
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'in_progress',
            'started_at' => now(),
            'created_by' => $owner->id,
            'updated_by' => $owner->id,
        ]);
        Sanctum::actingAs(User::factory()->create());

        $this->getJson("/api/v1/hafazan/sessions/$session->id")->assertForbidden();
        $this->postJson("/api/v1/hafazan/sessions/$session->id/complete", [
            'duration_seconds' => 60,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 1,
            ])->all(),
        ])->assertForbidden();
    }

    private function learningContext(): array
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
        $mission = Mission::query()->create([
            'child_id' => $child->id,
            'title' => 'An-Nas Starter',
            'mission_type' => 'memorization',
            'status' => 'active',
            'target_ayahs' => 3,
            'start_date' => now()->toDateString(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $mission->missionSurahs()->create([
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'sequence_order' => 1,
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        return [$parent, $child, $mission, $surah, $ayahs];
    }

    private function assertInitialRecallSchedule(string $childId, Collection $ayahs): void
    {
        $entries = MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('ayah_id', $ayahs->pluck('id'))
            ->get();

        $this->assertCount($ayahs->count(), $entries);
        $this->assertTrue($entries->every(
            fn (MemorizationBank $entry): bool => $entry->successful_recalls === 1
                && $entry->repetition_count === 1
                && $entry->interval_days === 1
                && $entry->next_revision_at->equalTo($entry->last_reviewed_at->copy()->addDay()),
        ));
    }
}
