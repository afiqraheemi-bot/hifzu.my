<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BankHafazanApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_list_the_memorization_bank_for_their_child(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->bankContext();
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
            'memorization_status' => 'learning',
            'next_revision_at' => now()->addDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/bank-hafazan")
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.ayah.id', $ayahs[0]->id);
    }

    public function test_memorization_bank_can_be_filtered_by_status(): void
    {
        [$parent, $child, $surah, $ayahs] = $this->bankContext();
        Sanctum::actingAs($parent);

        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[0]->id,
            'memorization_status' => 'mastered',
            'next_revision_at' => now()->addWeek(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);
        MemorizationBank::query()->create([
            'child_id' => $child->id,
            'ayah_id' => $ayahs[1]->id,
            'memorization_status' => 'learning',
            'next_revision_at' => now()->addDay(),
            'created_by' => $parent->id,
            'updated_by' => $parent->id,
        ]);

        $this->getJson("/api/v1/children/$child->id/bank-hafazan?status=mastered")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.memorization_status', 'mastered');
    }

    public function test_an_invalid_status_filter_is_rejected(): void
    {
        [$parent, $child] = $this->bankContext();
        Sanctum::actingAs($parent);

        $this->getJson("/api/v1/children/$child->id/bank-hafazan?status=bogus")
            ->assertUnprocessable()
            ->assertJsonValidationErrors('status');
    }

    public function test_parent_cannot_list_another_parents_child_memorization_bank(): void
    {
        [$parent, $child] = $this->bankContext();

        Sanctum::actingAs(User::factory()->create());

        $this->getJson("/api/v1/children/$child->id/bank-hafazan")->assertNotFound();
    }

    private function bankContext(): array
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
        $ayahs = collect(range(1, 2))->map(fn (int $number) => Ayah::query()->create([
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
