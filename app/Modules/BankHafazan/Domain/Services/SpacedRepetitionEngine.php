<?php

namespace App\Modules\BankHafazan\Domain\Services;

use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;
use Illuminate\Support\Carbon;

class SpacedRepetitionEngine
{
    /**
     * Compute the SM-2-derived attribute changes for a memorization bank entry
     * after a Hafazan or Murajaah review.
     *
     * @return array<string, mixed>
     */
    public function review(MemorizationBank $bank, bool $recalled, int $mistakesCount): array
    {
        $quality = match (true) {
            ! $recalled => 2,
            $mistakesCount > 0 => 4,
            default => 5,
        };

        $easeFactor = (float) ($bank->ease_factor ?? 2.5);
        $repetitionCount = $bank->repetition_count ?? 0;
        $intervalDays = $bank->interval_days ?? 1;
        $successfulRecalls = $bank->successful_recalls ?? 0;
        $failedRecalls = $bank->failed_recalls ?? 0;
        $status = $bank->memorization_status ?? 'learning';
        $now = Carbon::now();

        if ($quality < 3) {
            $failedRecalls++;
            $repetitionCount = 0;
            $intervalDays = 1;
            $status = $status === 'learning' ? 'learning' : 'weak';
        } else {
            $successfulRecalls++;
            $easeFactor = max(1.3, $easeFactor + (0.1 - (5 - $quality) * (0.08 + (5 - $quality) * 0.02)));
            $repetitionCount++;
            $intervalDays = match (true) {
                $repetitionCount === 1 => 1,
                $repetitionCount === 2 => 6,
                default => (int) round($intervalDays * $easeFactor),
            };
            $status = match (true) {
                $repetitionCount >= 5 && $easeFactor >= 2.5 => 'mastered',
                $repetitionCount >= 2 => 'memorized',
                default => $status === 'weak' ? 'learning' : $status,
            };
        }

        $retentionTotal = $successfulRecalls + $failedRecalls;
        $retentionScore = $retentionTotal > 0
            ? round($successfulRecalls / $retentionTotal * 100, 2)
            : null;

        return [
            'ease_factor' => round($easeFactor, 2),
            'repetition_count' => $repetitionCount,
            'interval_days' => $intervalDays,
            'successful_recalls' => $successfulRecalls,
            'failed_recalls' => $failedRecalls,
            'retention_score' => $retentionScore,
            'memorization_status' => $status,
            'last_reviewed_at' => $now,
            'next_revision_at' => $now->copy()->addDays($intervalDays),
            'memorized_at' => $bank->memorized_at ?? (in_array($status, ['memorized', 'mastered'], true) ? $now : null),
        ];
    }
}
