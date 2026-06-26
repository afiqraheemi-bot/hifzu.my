<?php

namespace App\Console\Commands;

use App\Modules\AI\Infrastructure\Models\ValidationRecitation;
use App\Modules\AI\Infrastructure\Models\ValidationReview;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;

class GenerateWeeklyValidationReport extends Command
{
    protected $signature = 'validation:weekly-report
                            {--week= : ISO week (YYYY-WNN) to report on; defaults to last completed week}
                            {--output=storage : storage|stdout}';

    protected $description = 'Generate weekly confusion matrix from validation reviews';

    public function handle(): int
    {
        [$from, $to] = $this->resolveWindow();

        $this->info("Generating validation report: {$from->toDateString()} → {$to->toDateString()}");

        $reviews = ValidationReview::with('recitation')
            ->whereBetween('reviewed_at', [$from, $to])
            ->get();

        if ($reviews->isEmpty()) {
            $this->warn('No reviews in this window.');

            return self::SUCCESS;
        }

        $matrix  = $this->buildConfusionMatrix($reviews);
        $dataset = $this->buildDatasetSummary($from, $to);
        $report  = $this->formatReport($matrix, $dataset, $from, $to);

        if ($this->option('output') === 'stdout') {
            $this->line($report);
        } else {
            $path = 'validation/reports/weekly-' . $from->format('Y-\WW') . '.txt';
            Storage::put($path, $report);
            $this->info("Report saved to storage: {$path}");
        }

        return self::SUCCESS;
    }

    // ── Confusion matrix ──────────────────────────────────────────────────

    private function buildConfusionMatrix($reviews): array
    {
        $matrix = [
            'tp' => 0, // engine passed,  reviewer correct
            'tn' => 0, // engine failed,  reviewer incorrect
            'fp' => 0, // engine passed,  reviewer incorrect  (false positive)
            'fn' => 0, // engine failed,  reviewer correct    (false negative)
        ];

        $disagreeByType = array_fill_keys(ValidationReview::DISAGREEMENT_TYPES, 0);
        $reviewerVerdicts = ['correct' => 0, 'incorrect' => 0, 'uncertain' => 0];

        foreach ($reviews as $review) {
            $engine   = $review->engine_verdict;   // passed | failed
            $reviewer = $review->reviewer_verdict; // correct | incorrect | uncertain

            $reviewerVerdicts[$reviewer] = ($reviewerVerdicts[$reviewer] ?? 0) + 1;

            if ($reviewer === 'uncertain') {
                continue;
            }

            $enginePassed    = $engine === 'passed';
            $reviewerCorrect = $reviewer === 'correct';

            if ($enginePassed && $reviewerCorrect) {
                $matrix['tp']++;
            } elseif (! $enginePassed && ! $reviewerCorrect) {
                $matrix['tn']++;
            } elseif ($enginePassed && ! $reviewerCorrect) {
                $matrix['fp']++;
            } elseif (! $enginePassed && $reviewerCorrect) {
                $matrix['fn']++;
            }

            if ($review->disagreement_type && $review->disagreement_type !== 'no_disagreement') {
                $disagreeByType[$review->disagreement_type]++;
            }
        }

        $total = $matrix['tp'] + $matrix['tn'] + $matrix['fp'] + $matrix['fn'];

        return [
            'matrix'          => $matrix,
            'total_reviewed'  => $reviews->count(),
            'total_decisive'  => $total,
            'uncertain_count' => $reviewerVerdicts['uncertain'],
            'accuracy'        => $total > 0 ? round(($matrix['tp'] + $matrix['tn']) / $total * 100, 1) : null,
            'precision'       => ($matrix['tp'] + $matrix['fp']) > 0
                                    ? round($matrix['tp'] / ($matrix['tp'] + $matrix['fp']) * 100, 1)
                                    : null,
            'recall'          => ($matrix['tp'] + $matrix['fn']) > 0
                                    ? round($matrix['tp'] / ($matrix['tp'] + $matrix['fn']) * 100, 1)
                                    : null,
            'false_positive_rate' => ($matrix['fp'] + $matrix['tn']) > 0
                                        ? round($matrix['fp'] / ($matrix['fp'] + $matrix['tn']) * 100, 1)
                                        : null,
            'false_negative_rate' => ($matrix['fn'] + $matrix['tp']) > 0
                                        ? round($matrix['fn'] / ($matrix['fn'] + $matrix['tp']) * 100, 1)
                                        : null,
            'disagreement_by_type' => $disagreeByType,
            'reviewer_verdicts'    => $reviewerVerdicts,
        ];
    }

    // ── Dataset diversity summary ─────────────────────────────────────────

    private function buildDatasetSummary(Carbon $from, Carbon $to): array
    {
        $recitations = ValidationRecitation::whereBetween('created_at', [$from, $to])->get();

        $bySource    = $recitations->groupBy('source')->map->count();
        $byAgeGroup  = $recitations->groupBy('reciter_age_group')->map->count();
        $flagged     = $recitations->whereNotNull('user_reported_issue')->count();
        $reviewed    = $recitations->whereIn('review_status', ['reviewed'])->count();
        $avgScore    = $recitations->avg('accuracy_score');
        $uniqueUsers = $recitations->pluck('user_id')->filter()->unique()->count();

        return [
            'total_recitations' => $recitations->count(),
            'unique_users'      => $uniqueUsers,
            'by_source'         => $bySource->toArray(),
            'by_age_group'      => $byAgeGroup->toArray(),
            'flagged_by_users'  => $flagged,
            'reviewed_count'    => $reviewed,
            'avg_accuracy_score' => $avgScore !== null ? round($avgScore, 1) : null,
        ];
    }

    // ── Formatter ─────────────────────────────────────────────────────────

    private function formatReport(array $matrix, array $dataset, Carbon $from, Carbon $to): string
    {
        $sep = str_repeat('═', 60);
        $bar = str_repeat('─', 60);

        $lines = [];
        $lines[] = $sep;
        $lines[] = '  HIFZU RECITATION ENGINE — WEEKLY VALIDATION REPORT';
        $lines[] = "  Week: {$from->toDateString()} to {$to->toDateString()}";
        $lines[] = '  Generated: ' . now()->toDateTimeString();
        $lines[] = $sep;
        $lines[] = '';

        // Dataset summary
        $lines[] = '  DATASET';
        $lines[] = $bar;
        $lines[] = sprintf('  Total recitations:    %d', $dataset['total_recitations']);
        $lines[] = sprintf('  Unique users:         %d', $dataset['unique_users']);
        $lines[] = sprintf('  Average score:        %s%%', $dataset['avg_accuracy_score'] ?? 'N/A');
        $lines[] = sprintf('  Flagged by users:     %d', $dataset['flagged_by_users']);
        $lines[] = sprintf('  Reviewed:             %d', $dataset['reviewed_count']);
        $lines[] = '';

        foreach ($dataset['by_source'] as $src => $count) {
            $lines[] = sprintf('  Source %-14s %d', $src . ':', $count);
        }
        $lines[] = '';

        foreach ($dataset['by_age_group'] as $grp => $count) {
            $lines[] = sprintf('  Age group %-10s %d', ($grp ?: 'unknown') . ':', $count);
        }
        $lines[] = '';

        // Confusion matrix
        $lines[] = '  CONFUSION MATRIX (engine verdict vs reviewer ground truth)';
        $lines[] = $bar;
        $lines[] = '                      Reviewer: CORRECT   Reviewer: INCORRECT';
        $lines[] = sprintf('  Engine: PASSED          %6d (TP)       %6d (FP)', $matrix['matrix']['tp'], $matrix['matrix']['fp']);
        $lines[] = sprintf('  Engine: FAILED          %6d (FN)       %6d (TN)', $matrix['matrix']['fn'], $matrix['matrix']['tn']);
        $lines[] = '';
        $lines[] = sprintf('  Total reviewed (decisive): %d', $matrix['total_decisive']);
        $lines[] = sprintf('  Uncertain reviews skipped: %d', $matrix['uncertain_count']);
        $lines[] = '';

        // Metrics
        $lines[] = '  METRICS';
        $lines[] = $bar;
        $lines[] = sprintf('  Engine accuracy:       %s%%', $matrix['accuracy'] ?? 'N/A');
        $lines[] = sprintf('  Precision (no false+): %s%%', $matrix['precision'] ?? 'N/A');
        $lines[] = sprintf('  Recall (no false-):    %s%%', $matrix['recall'] ?? 'N/A');
        $lines[] = sprintf('  False positive rate:   %s%%', $matrix['false_positive_rate'] ?? 'N/A');
        $lines[] = sprintf('  False negative rate:   %s%%', $matrix['false_negative_rate'] ?? 'N/A');
        $lines[] = '';

        // Disagreement breakdown
        $lines[] = '  DISAGREEMENT ROOT CAUSES';
        $lines[] = $bar;

        $totalDisagree = array_sum($matrix['disagreement_by_type']);

        foreach ($matrix['disagreement_by_type'] as $type => $count) {
            $pct = $totalDisagree > 0 ? round($count / $totalDisagree * 100) : 0;
            $lines[] = sprintf('  %-28s %3d  (%d%%)', $type . ':', $count, $pct);
        }

        $lines[] = '';
        $lines[] = $sep;

        return implode("\n", $lines) . "\n";
    }

    // ── Window resolution ─────────────────────────────────────────────────

    private function resolveWindow(): array
    {
        $weekParam = $this->option('week');

        if ($weekParam !== null && preg_match('/^(\d{4})-W(\d{2})$/', $weekParam, $m)) {
            $from = Carbon::now()->setISODate((int) $m[1], (int) $m[2])->startOfWeek();
        } else {
            // Default: the completed calendar week that ended most recently
            $from = Carbon::now()->subWeek()->startOfWeek();
        }

        $to = $from->copy()->endOfWeek();

        return [$from, $to];
    }
}
