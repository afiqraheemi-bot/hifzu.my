<?php

namespace Tests\Feature;

use App\Modules\AI\Infrastructure\Models\ValidationRecitation;
use App\Modules\AI\Infrastructure\Models\ValidationReview;
use App\Modules\Auth\Infrastructure\Models\User;
use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ValidationDatasetApiTest extends TestCase
{
    use RefreshDatabase;

    // ── Data collection via assessment endpoint ───────────────────────────

    public function test_assessment_creates_validation_record_and_returns_validation_id(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript'  => 'قل هو الله احد',
        ])->assertOk();

        $response->assertJsonStructure(['data', 'validation_id']);

        $validationId = $response->json('validation_id');
        $this->assertNotNull($validationId);
        $this->assertDatabaseHas('validation_recitations', [
            'id'     => $validationId,
            'source' => 'transcript',
        ]);
    }

    public function test_validation_record_stores_full_engine_output(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript'  => 'قل هو الله احد',
        ])->assertOk();

        $record = ValidationRecitation::find($response->json('validation_id'));
        $this->assertNotNull($record);
        $this->assertSame($user->id, $record->user_id);
        $this->assertSame('transcript', $record->source);
        $this->assertSame('not_reviewed', $record->review_status);
        $this->assertNotNull($record->accuracy_score);
        $this->assertIsArray($record->errors_json);
        $this->assertIsArray($record->words_json);
    }

    public function test_validation_record_derives_child_age_group(): void
    {
        $user  = User::factory()->create();
        $child = Child::factory()->create([
            'user_id'       => $user->id,
            'date_of_birth' => now()->subYears(8)->toDateString(),
        ]);
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript'  => 'قل هو الله احد',
            'child_id'    => $child->id,
        ])->assertOk();

        $record = ValidationRecitation::find($response->json('validation_id'));
        $this->assertSame('child', $record->reciter_age_group);
        $this->assertSame($child->id, $record->child_id);
    }

    // ── User flag endpoint ────────────────────────────────────────────────

    public function test_authenticated_user_can_flag_their_recitation(): void
    {
        $user   = User::factory()->create();
        $record = ValidationRecitation::factory()->create(['user_id' => $user->id]);
        Sanctum::actingAs($user);

        $this->postJson("/api/v1/ai/recitation/{$record->id}/flag", [
            'issue_type'      => 'wrong_score',
            'correction_text' => 'I recited it correctly.',
        ])->assertOk();

        $record->refresh();
        $this->assertSame('wrong_score', $record->user_reported_issue);
        $this->assertSame('needs_review', $record->review_status);
        $this->assertNotNull($record->user_reported_at);
    }

    public function test_user_cannot_flag_another_users_recitation(): void
    {
        $owner  = User::factory()->create();
        $other  = User::factory()->create();
        $record = ValidationRecitation::factory()->create(['user_id' => $owner->id]);
        Sanctum::actingAs($other);

        $this->postJson("/api/v1/ai/recitation/{$record->id}/flag", [
            'issue_type' => 'wrong_score',
        ])->assertForbidden();
    }

    public function test_duplicate_flag_returns_conflict(): void
    {
        $user   = User::factory()->create();
        $record = ValidationRecitation::factory()->create([
            'user_id'             => $user->id,
            'user_reported_issue' => 'wrong_score',
        ]);
        Sanctum::actingAs($user);

        $this->postJson("/api/v1/ai/recitation/{$record->id}/flag", [
            'issue_type' => 'false_error',
        ])->assertStatus(409);
    }

    // ── Internal reviewer API ─────────────────────────────────────────────

    public function test_internal_user_can_view_review_queue(): void
    {
        $reviewer = User::factory()->create(['role' => 'internal']);
        ValidationRecitation::factory()->count(3)->create(['review_status' => 'needs_review']);
        Sanctum::actingAs($reviewer);

        $response = $this->getJson('/internal/validation/queue')->assertOk();

        $this->assertGreaterThanOrEqual(3, $response->json('total'));
    }

    public function test_non_internal_user_cannot_access_review_queue(): void
    {
        $parent = User::factory()->create(['role' => 'parent']);
        Sanctum::actingAs($parent);

        $this->getJson('/internal/validation/queue')->assertForbidden();
    }

    public function test_internal_user_can_view_recitation_detail(): void
    {
        $reviewer   = User::factory()->create(['role' => 'internal']);
        $recitation = ValidationRecitation::factory()->create();
        Sanctum::actingAs($reviewer);

        $response = $this->getJson("/internal/validation/{$recitation->id}")->assertOk();

        $response->assertJsonPath('id', $recitation->id);
        $response->assertJsonStructure([
            'id', 'target_text', 'transcript', 'accuracy_score',
            'errors', 'words', 'review_status', 'engine_verdict', 'reviews',
        ]);
    }

    public function test_reviewer_can_submit_review_and_increments_review_count(): void
    {
        $reviewer   = User::factory()->create(['role' => 'internal']);
        $recitation = ValidationRecitation::factory()->create(['accuracy_score' => 45.0]);
        Sanctum::actingAs($reviewer);

        $this->postJson("/internal/validation/{$recitation->id}/review", [
            'reviewer_verdict'  => 'correct',
            'disagreement_type' => 'scoring_error',
            'session_tags'      => ['speed' => 'slow', 'gender' => 'female'],
            'reviewer_notes'    => 'Child recited perfectly but score was wrong.',
        ])->assertCreated()->assertJsonStructure(['review_id']);

        $recitation->refresh();
        $this->assertSame(1, $recitation->review_count);
        $this->assertSame('reviewed', $recitation->review_status);

        $review = ValidationReview::where('validation_recitation_id', $recitation->id)->first();
        $this->assertNotNull($review);
        $this->assertSame('failed', $review->engine_verdict);   // 45% < 80%
        $this->assertSame('correct', $review->reviewer_verdict);
        $this->assertSame('scoring_error', $review->disagreement_type);
        $this->assertSame('slow', $review->session_tags['speed']);
    }

    public function test_review_invalid_disagreement_type_is_rejected(): void
    {
        $reviewer   = User::factory()->create(['role' => 'internal']);
        $recitation = ValidationRecitation::factory()->create();
        Sanctum::actingAs($reviewer);

        $this->postJson("/internal/validation/{$recitation->id}/review", [
            'reviewer_verdict'  => 'correct',
            'disagreement_type' => 'completely_made_up',
        ])->assertUnprocessable();
    }

    // ── Weekly report command ─────────────────────────────────────────────

    public function test_weekly_report_command_runs_without_error(): void
    {
        // Seed a week of reviews
        $reviewer   = User::factory()->create(['role' => 'internal']);
        $recitation = ValidationRecitation::factory()->create(['accuracy_score' => 95.0]);
        ValidationReview::factory()->create([
            'validation_recitation_id' => $recitation->id,
            'reviewer_id'              => $reviewer->id,
            'engine_verdict'           => 'passed',
            'reviewer_verdict'         => 'correct',
            'disagreement_type'        => 'no_disagreement',
            'reviewed_at'              => now(),
        ]);

        $this->artisan('validation:weekly-report', [
            '--output' => 'stdout',
            '--week'   => now()->format('Y-\WW'), // current week contains the seeded reviews
        ])->assertSuccessful()->expectsOutputToContain('CONFUSION MATRIX');
    }
}
