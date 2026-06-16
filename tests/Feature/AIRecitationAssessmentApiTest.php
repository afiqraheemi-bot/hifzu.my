<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AIRecitationAssessmentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_can_assess_recitation_transcript(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الله احد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_assessment_returns_error_locations_for_incorrect_words(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الرحمن أحد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 75)
            ->assertJsonPath('data.errors.0.index', 2)
            ->assertJsonPath('data.errors.0.target', 'الله')
            ->assertJsonPath('data.errors.0.spoken', 'الرحمن');

        $this->assertFalse($response->json('data.words.2.is_correct'));
    }

    public function test_assessment_requires_authentication(): void
    {
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الله أحد',
        ])->assertUnauthorized();
    }
}
