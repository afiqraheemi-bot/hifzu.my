<?php

use App\Modules\Pilot\Presentation\Http\Controllers\PilotAnalyticsController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum'])->prefix('api/v1/pilot')->name('api.v1.pilot.')->group(function (): void {
    Route::post('events', [PilotAnalyticsController::class, 'store'])->name('events.store');
});
