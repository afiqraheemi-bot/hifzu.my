<?php

namespace Tests\Feature;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * End-to-end smoke test for the full beta journey described in
 * docs/HIFZU_E2E_BETA_SMOKE_TEST.md, exercised through the real public API
 * surface (register -> login -> ... -> dashboard) using a single bearer
 * token, rather than Sanctum::actingAs().
 */
class BetaJourneySmokeTest extends TestCase
{
    use RefreshDatabase;

    public function test_full_beta_journey_from_registration_to_dashboard(): void
    {
        // 1. Parent registers and logs in.
        $register = $this->postJson('/api/v1/auth/register', [
            'name' => 'Afiq Rahim',
            'email' => 'beta-parent@example.com',
            'phone' => '+60123456789',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'device_name' => 'iPhone',
        ])->assertCreated()->assertJsonPath('data.user.role', 'parent');

        $parentId = $register->json('data.user.id');

        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'beta-parent@example.com',
            'password' => 'password123',
            'device_name' => 'iPhone',
        ])->assertOk();

        $token = $login->json('data.token');
        $this->withToken($token)->getJson('/api/v1/auth/me')->assertOk();

        // 2. Parent creates/selects a child profile.
        $childId = $this->withToken($token)->postJson('/api/v1/children', [
            'name' => 'Aisyah',
            'date_of_birth' => '2018-05-10',
            'gender' => 'female',
            'learning_level' => 'beginner',
        ])->assertCreated()->json('data.id');

        // Seed a surah + ayahs so the parent has Quran content to pick from.
        // This mirrors the fixture pattern used by HafazanApiTest/MurajaahApiTest
        // and does not touch the locked production Quran dataset/seeder.
        $surah = Surah::query()->create([
            'surah_number' => 114,
            'name_arabic' => 'الناس',
            'name_transliteration' => 'An-Nas',
            'name_translation' => 'Mankind',
            'revelation_type' => 'meccan',
            'ayah_count' => 3,
            'juz_start' => 30,
            'created_by' => $parentId,
            'updated_by' => $parentId,
        ]);
        $ayahs = collect(range(1, 3))->map(fn (int $number) => Ayah::query()->create([
            'surah_id' => $surah->id,
            'ayah_number' => $number,
            'juz_number' => 30,
            'text_uthmani' => "Ayah $number",
            'text_translation' => "Translation $number",
            'audio_url' => "https://example.com/$number.mp3",
            'created_by' => $parentId,
            'updated_by' => $parentId,
        ]));

        // 3. User opens the Quran / Mission list (public Quran read + mission list).
        $this->getJson('/api/v1/surahs')->assertOk();
        $this->withToken($token)
            ->getJson("/api/v1/children/$childId/missions")
            ->assertOk()
            ->assertJsonCount(0, 'data');

        // 4-5. User selects "Misi Pilihan Saya" and picks the An-Nas surah.
        $missionId = $this->withToken($token)->postJson("/api/v1/children/$childId/missions", [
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
        ])->assertCreated()->assertJsonPath('data.status', 'active')->json('data.id');

        // 6. User starts a Hafazan session.
        $sessionId = $this->withToken($token)->postJson("/api/v1/children/$childId/hafazan/sessions", [
            'mission_id' => $missionId,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => $surah->ayah_count,
        ])->assertCreated()->json('data.id');

        // 7. User completes the Hafazan session.
        $this->withToken($token)->postJson("/api/v1/hafazan/sessions/$sessionId/complete", [
            'duration_seconds' => 180,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 1,
                'mistakes_count' => 0,
            ])->all(),
        ])->assertOk()->assertJsonPath('data.xp_earned', 30);

        // 8. System creates memorization_bank entries.
        $this->assertDatabaseCount('memorization_bank', $surah->ayah_count);

        // 9. next_revision_at is set to +1 day for the first completion.
        $bankEntries = MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('ayah_id', $ayahs->pluck('id'))
            ->get();
        $this->assertCount($surah->ayah_count, $bankEntries);
        $this->assertTrue($bankEntries->every(
            fn (MemorizationBank $entry): bool => $entry->successful_recalls === 1
                && $entry->repetition_count === 1
                && $entry->interval_days === 1
                && $entry->next_revision_at->equalTo($entry->last_reviewed_at->copy()->addDay()),
        ));

        // 10. Murajaah due queue is empty today.
        $this->withToken($token)
            ->getJson("/api/v1/children/$childId/murajaah/due")
            ->assertOk()
            ->assertJsonCount(0, 'data');

        // 11. Force next_revision_at to "today" by travelling 1 day forward;
        // the Murajaah list should now show all 3 ayahs.
        $this->travel(1)->day();

        $due = $this->withToken($token)
            ->getJson("/api/v1/children/$childId/murajaah/due")
            ->assertOk()
            ->assertJsonCount($surah->ayah_count, 'data');
        $this->assertEqualsCanonicalizing(
            $ayahs->pluck('id')->all(),
            collect($due->json('data'))->pluck('ayah_id')->all(),
        );

        // 12. Completing Murajaah updates repetition_count, retention_score,
        // interval_days, and next_revision_at.
        $murajaahSessionId = $this->withToken($token)->postJson("/api/v1/children/$childId/murajaah/sessions", [
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => $surah->ayah_count,
            'murajaah_type' => 'manual',
        ])->assertCreated()->assertJsonPath('data.status', 'scheduled')->json('data.id');

        $this->withToken($token)->postJson("/api/v1/murajaah/sessions/$murajaahSessionId/complete", [
            'duration_seconds' => 90,
            'attempts' => $ayahs->map(fn (Ayah $ayah) => [
                'ayah_id' => $ayah->id,
                'recalled' => true,
                'repetitions' => 1,
                'mistakes_count' => 0,
            ])->all(),
        ])->assertOk()
            ->assertJsonPath('data.status', 'completed')
            ->assertJsonPath('data.xp_earned', 15);

        $reviewed = MemorizationBank::query()
            ->where('child_id', $childId)
            ->whereIn('ayah_id', $ayahs->pluck('id'))
            ->get();
        $this->assertTrue($reviewed->every(
            fn (MemorizationBank $entry): bool => $entry->repetition_count === 2
                && $entry->interval_days === 6
                && $entry->memorization_status === 'memorized'
                && (float) $entry->retention_score === 100.0
                && $entry->next_revision_at->equalTo($entry->last_reviewed_at->copy()->addDays(6)),
        ));

        // 13. XP and streak update correctly across both completions.
        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertOk();

        // 14. Dashboard reflects the latest progress.
        $dashboard = $this->withToken($token)
            ->getJson("/api/v1/children/$childId/dashboard")
            ->assertOk()
            ->assertJsonPath('data.xp.total', 45)
            ->assertJsonPath('data.xp.level', 1)
            ->assertJsonPath('data.streak.current', 2)
            ->assertJsonPath('data.streak.longest', 2)
            ->assertJsonPath('data.murajaah.due_today', 0)
            ->assertJsonPath('data.memorized_verses.count', 3);

        $this->assertSame(45, $dashboard->json('data.xp.total'));
    }
}
