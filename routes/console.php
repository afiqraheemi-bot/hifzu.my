<?php

use App\Console\Commands\GenerateWeeklyValidationReport;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Every Monday at 06:00 MYT (UTC+8 = 22:00 UTC Sunday) — generate the previous week's report.
Schedule::command(GenerateWeeklyValidationReport::class)
    ->weeklyOn(1, '22:00')
    ->timezone('UTC')
    ->withoutOverlapping()
    ->runInBackground()
    ->description('Weekly validation confusion matrix');
