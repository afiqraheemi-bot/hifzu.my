<?php

namespace App\Modules\Hafazan\Application\Actions;

use App\Modules\BankHafazan\Application\Actions\ReviewMemorizationBankEntry;
use App\Modules\Child\Application\Actions\RecordChildProgress;
use App\Modules\Hafazan\Domain\Repositories\HafazanSessionRepository;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Mission\Application\Actions\CompleteMissionIfMemorized;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class CompleteHafazanSession
{
    public function __construct(
        private readonly HafazanSessionRepository $sessions,
        private readonly ReviewMemorizationBankEntry $reviewBankEntry,
        private readonly RecordChildProgress $recordProgress,
        private readonly CompleteMissionIfMemorized $completeMissionIfMemorized,
    ) {}

    public function execute(HafazanSession $session, string $parentId, array $attributes): HafazanSession
    {
        $attempts = $attributes['attempts'];
        $this->validateAttempts($session, $attempts);

        $recalled = count(array_filter($attempts, fn (array $attempt): bool => $attempt['recalled']));
        $attemptCount = count($attempts);
        $accuracy = round(($recalled / $attemptCount) * 100, 2);

        return DB::transaction(function () use (
            $session,
            $parentId,
            $attributes,
            $attempts,
            $recalled,
            $accuracy,
        ): HafazanSession {
            $attemptRows = array_map(fn (array $attempt): array => [
                'ayah_id' => $attempt['ayah_id'],
                'attempt_number' => 1,
                'attempt_type' => 'recall',
                'result' => $attempt['recalled'] ? 'recalled' : 'needs_work',
                'accuracy_score' => $attempt['recalled'] ? 100 : 0,
                'mistakes_count' => $attempt['mistakes_count'] ?? 0,
                'repetitions' => $attempt['repetitions'] ?? 0,
                'duration_seconds' => $attempt['duration_seconds'] ?? 0,
                'attempted_at' => now(),
                'created_by' => $parentId,
                'updated_by' => $parentId,
            ], $attempts);

            $xpEarned = $recalled * 10;

            $completed = $this->sessions->complete($session, [
                'status' => 'completed',
                'duration_seconds' => $attributes['duration_seconds'],
                'repetitions' => array_sum(array_column($attempts, 'repetitions')),
                'accuracy_score' => $accuracy,
                'mistakes_count' => array_sum(array_column($attempts, 'mistakes_count')),
                'xp_earned' => $xpEarned,
                'completed_at' => now(),
                'updated_by' => $parentId,
            ], $attemptRows);

            foreach ($attempts as $attempt) {
                $this->reviewBankEntry->execute(
                    $completed->child_id,
                    $attempt['ayah_id'],
                    $attempt['recalled'],
                    $attempt['mistakes_count'] ?? 0,
                    $parentId,
                    $completed->id,
                );
            }

            $this->recordProgress->execute($completed->child, $xpEarned, $parentId);

            $this->completeMissionIfMemorized->execute(
                $completed->child_id,
                $parentId,
                $completed->mission_id,
            );

            return $completed;
        });
    }

    private function validateAttempts(HafazanSession $session, array $attempts): void
    {
        $expected = Ayah::query()
            ->where('surah_id', $session->surah_id)
            ->whereBetween('ayah_number', [$session->start_ayah, $session->end_ayah])
            ->pluck('id')
            ->sort()
            ->values();
        $submitted = collect(array_column($attempts, 'ayah_id'))->sort()->values();

        if ($expected->isEmpty() || $expected->all() !== $submitted->all()) {
            throw ValidationException::withMessages([
                'attempts' => ['Submit exactly one attempt for every ayah in the session range.'],
            ]);
        }
    }
}
