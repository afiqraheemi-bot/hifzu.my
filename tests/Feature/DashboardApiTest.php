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
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_retrieve_the_dashboard_for_their_child(): void
    {
        [$parent, $child, $mission, $surah, $ayahs] = $this->dashboardContext();
        Sanctum::actingAs($parent);

        $session = HafazanSession::query()->create([
            'child_id' => $child->id,
            'mission_id' => $mission->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => 3,
            'status' => 'completed',
            'started_at' => now(),
            'completed_at' => now(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        $session->attempts()->createMany($ayahs->map(fn (Ayah $ayah) => [
            'ayah_id' => $ayah->id,
            'attempt_number' => 1,
            'attempt_type' => 'recall',
            'result' => 'recalled',
            'repetitions' => 3,
            'mistakes_count' => 0,
            'attempted_at' => now(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ])->all());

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
            'memorization_status' => 'mastered',
            'next_revision_at' => now()->addDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $child->update(['total_xp' => 120, 'current_streak' => 3, 'longest_streak' => 7]);

        $this->getJson("/api/v1/children/$child->id/dashboard")
            ->assertOk()
            ->assertJsonPath('data.child_id', $child->id)
            ->assertJsonPath('data.memorized_verses.count', 2)
            ->assertJsonPath('data.memorization.mastered_ayahs', 1)
            ->assertJsonPath('data.streak.current', 3)
            ->assertJsonPath('data.streak.longest', 7)
            ->assertJsonPath('data.murajaah.due_today', 1)
            ->assertJsonPath('data.mission_progress.mission_id', $mission->id)
            ->assertJsonPath('data.mission_progress.target_ayahs', 3)
            ->assertJsonPath('data.mission_progress.memorized_ayahs', 2)
            ->assertJsonPath('data.mission_progress.percent_complete', 66.67)
            ->assertJsonPath('data.xp.total', 120)
            ->assertJsonPath('data.xp.level', 2)
            ->assertJsonPath('data.xp.next_level_xp', 200);
    }

    public function test_dashboard_handles_a_child_with_no_active_mission_or_progress(): void
    {
        [$parent, $child] = $this->dashboardContext(withMission: false);
        Sanctum::actingAs($parent);

        $this->getJson("/api/v1/children/$child->id/dashboard")
            ->assertOk()
            ->assertJsonPath('data.memorized_verses.count', 0)
            ->assertJsonPath('data.memorization.mastered_ayahs', 0)
            ->assertJsonPath('data.streak.current', 0)
            ->assertJsonPath('data.murajaah.due_today', 0)
            ->assertJsonPath('data.mission_progress', null)
            ->assertJsonPath('data.xp.total', 0)
            ->assertJsonPath('data.xp.level', 1)
            ->assertJsonPath('data.xp.next_level_xp', 100);
    }

    public function test_dashboard_does_not_count_bank_entries_scheduled_later_today_as_due(): void
    {
        [$parent, $child, , , $ayahs] = $this->dashboardContext(withMission: false);
        Sanctum::actingAs($parent);

        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'memorized',
            'next_revision_at' => now()->addHour(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/dashboard")
            ->assertOk()
            ->assertJsonPath('data.murajaah.due_today', 0);
    }

    public function test_parent_cannot_view_another_parents_child_dashboard(): void
    {
        [, $child] = $this->dashboardContext(withMission: false);
        Sanctum::actingAs(User::factory()->create());

        $this->getJson("/api/v1/children/$child->id/dashboard")->assertNotFound();
    }

    private function dashboardContext(bool $withMission = true): array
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

        if (! $withMission) {
            return [$parent, $child, null, $surah, $ayahs];
        }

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
}
