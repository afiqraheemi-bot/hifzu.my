<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\BankHafazan\Application\Actions\ReviewMemorizationBankEntry;
use App\Modules\Child\Application\Actions\RecordChildProgress;
use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Mission\Application\Actions\CompleteMissionIfMemorized;
use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class CompleteMurajaahSession
{
    /**
     * Revision sessions award half the XP of a first-time Hafazan memorization.
     */
    private const XP_PER_RECALLED_AYAH = 5;

    public function __construct(
        private readonly MurajaahSessionRepository $sessions,
        private readonly ReviewMemorizationBankEntry $reviewBankEntry,
        private readonly RecordChildProgress $recordProgress,
        private readonly CompleteMissionIfMemorized $completeMissionIfMemorized,
    ) {}

    public function execute(MurajaahSession $session, string $parentId, array $attributes): MurajaahSession
    {
        $attempts = $attributes['attempts'];
        $this->validateAttempts($session, $attempts);

        $recalled = count(array_filter($attempts, fn (array $attempt): bool => $attempt['recalled']));
        $attemptCount = count($attempts);
        $accuracy = round(($recalled / $attemptCount) * 100, 2);
        $xpEarned = $recalled * self::XP_PER_RECALLED_AYAH;

        return DB::transaction(function () use ($session, $parentId, $attributes, $attempts, $accuracy, $xpEarned): MurajaahSession {
            $completed = $this->sessions->complete($session, [
                'status' => 'completed',
                'duration_seconds' => $attributes['duration_seconds'],
                'accuracy_score' => $accuracy,
                'mistakes_count' => array_sum(array_column($attempts, 'mistakes_count')),
                'xp_earned' => $xpEarned,
                'completed_at' => now(),
                'updated_by' => $parentId,
            ]);

            foreach ($attempts as $attempt) {
                $this->reviewBankEntry->execute(
                    $completed->child_id,
                    $attempt['ayah_id'],
                    $attempt['recalled'],
                    $attempt['mistakes_count'] ?? 0,
                    $parentId,
                );
            }

            $this->recordProgress->execute($completed->child, $xpEarned, $parentId);
            $this->completeMissionIfMemorized->execute($completed->child_id, $parentId);

            return $completed;
        });
    }

    private function validateAttempts(MurajaahSession $session, array $attempts): void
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
