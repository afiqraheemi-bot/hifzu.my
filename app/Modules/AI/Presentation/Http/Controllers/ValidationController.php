<?php

namespace App\Modules\AI\Presentation\Http\Controllers;

use App\Modules\AI\Infrastructure\Models\ValidationRecitation;
use App\Modules\AI\Infrastructure\Models\ValidationReview;
use App\Modules\AI\Presentation\Http\Requests\FlagRecitationRequest;
use App\Modules\AI\Presentation\Http\Requests\SubmitReviewRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ValidationController
{
    // ── User-facing ────────────────────────────────────────────────────────

    /**
     * POST /api/v1/ai/recitation/{validationId}/flag
     *
     * Authenticated user flags their own recitation as incorrectly assessed.
     */
    public function flag(FlagRecitationRequest $request, string $validationId): JsonResponse
    {
        $recitation = ValidationRecitation::findOrFail($validationId);

        // Users may only flag their own recitations.
        if ($recitation->user_id !== null && $recitation->user_id !== $request->user()?->id) {
            abort(403);
        }

        if ($recitation->user_reported_issue !== null) {
            return response()->json(['message' => 'Already flagged.'], 409);
        }

        $recitation->update([
            'user_reported_issue'  => $request->input('issue_type'),
            'user_correction_text' => $request->input('correction_text'),
            'user_reported_at'     => now(),
            'review_status'        => 'needs_review',
        ]);

        return response()->json(['message' => 'Flagged for review.'], 200);
    }

    // ── Internal reviewer API ──────────────────────────────────────────────

    /**
     * GET /internal/validation/queue
     *
     * List recitations that need review. Internal role required.
     */
    public function queue(Request $request): JsonResponse
    {
        $this->requireInternal($request);

        $query = ValidationRecitation::query()
            ->whereIn('review_status', ['needs_review', 'not_reviewed'])
            ->orderBy('user_reported_issue', 'desc') // flagged first
            ->orderBy('created_at', 'asc');

        if ($request->has('status')) {
            $query->where('review_status', $request->input('status'));
        }

        if ($request->boolean('audio_only')) {
            $query->where('source', 'audio')->whereNotNull('audio_path');
        }

        $recitations = $query->paginate(50)->through(fn ($r) => [
            'id'                   => $r->id,
            'source'               => $r->source,
            'accuracy_score'       => $r->accuracy_score,
            'critical_error_count' => $r->critical_error_count,
            'reciter_age_group'    => $r->reciter_age_group,
            'user_reported_issue'  => $r->user_reported_issue,
            'review_status'        => $r->review_status,
            'review_count'         => $r->review_count,
            'has_audio'            => $r->audio_path !== null,
            'created_at'           => $r->created_at?->toIso8601String(),
        ]);

        return response()->json($recitations);
    }

    /**
     * GET /internal/validation/{id}
     *
     * Full recitation detail for review. Internal role required.
     */
    public function show(Request $request, string $id): JsonResponse
    {
        $this->requireInternal($request);

        $recitation = ValidationRecitation::with('reviews.reviewer')->findOrFail($id);

        return response()->json([
            'id'                   => $recitation->id,
            'source'               => $recitation->source,
            'target_text'          => $recitation->target_text,
            'transcript'           => $recitation->transcript,
            'audio_path'           => $recitation->audio_path,
            'audio_duration_ms'    => $recitation->audio_duration_ms,
            'stt_provider'         => $recitation->stt_provider,
            'stt_confidence'       => $recitation->stt_confidence,
            'accuracy_score'       => $recitation->accuracy_score,
            'critical_error_count' => $recitation->critical_error_count,
            'warning_count'        => $recitation->warning_count,
            'tajwid_note_count'    => $recitation->tajwid_note_count,
            'errors'               => $recitation->errors_json,
            'words'                => $recitation->words_json,
            'ayahs'                => $recitation->ayahs_json,
            'reciter_age_group'    => $recitation->reciter_age_group,
            'reciter_age_months'   => $recitation->reciter_age_months,
            'user_reported_issue'  => $recitation->user_reported_issue,
            'user_correction_text' => $recitation->user_correction_text,
            'review_status'        => $recitation->review_status,
            'engine_verdict'       => $recitation->engineVerdict(),
            'reviews'              => $recitation->reviews->map(fn ($rv) => [
                'id'                => $rv->id,
                'reviewer'          => $rv->reviewer?->name,
                'engine_verdict'    => $rv->engine_verdict,
                'reviewer_verdict'  => $rv->reviewer_verdict,
                'disagreement_type' => $rv->disagreement_type,
                'session_tags'      => $rv->session_tags,
                'reviewer_notes'    => $rv->reviewer_notes,
                'reviewed_at'       => $rv->reviewed_at?->toIso8601String(),
            ]),
            'created_at'           => $recitation->created_at?->toIso8601String(),
        ]);
    }

    /**
     * POST /internal/validation/{id}/review
     *
     * Submit a reviewer's classification. Internal role required.
     */
    public function review(SubmitReviewRequest $request, string $id): JsonResponse
    {
        $this->requireInternal($request);

        $recitation = ValidationRecitation::findOrFail($id);

        $review = ValidationReview::create([
            'validation_recitation_id' => $recitation->id,
            'reviewer_id'              => $request->user()->id,
            'engine_verdict'           => $recitation->engineVerdict(),
            'reviewer_verdict'         => $request->input('reviewer_verdict'),
            'disagreement_type'        => $request->input('disagreement_type'),
            'disputed_word_index'      => $request->input('disputed_word_index'),
            'disputed_error_type'      => $request->input('disputed_error_type'),
            'session_tags'             => $request->input('session_tags'),
            'reviewer_notes'           => $request->input('reviewer_notes'),
            'reviewed_at'              => now(),
        ]);

        $recitation->increment('review_count');
        $recitation->update(['review_status' => 'reviewed']);

        return response()->json(['review_id' => $review->id], 201);
    }

    private function requireInternal(Request $request): void
    {
        $user = $request->user();
        if ($user === null || $user->role !== 'internal') {
            abort(403, 'Internal access only.');
        }
    }
}
