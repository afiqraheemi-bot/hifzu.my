<?php

use App\Modules\AI\Presentation\Http\Controllers\LiveSttController;
use App\Modules\AI\Presentation\Http\Controllers\RecitationAssessmentController;
use App\Modules\AI\Presentation\Http\Controllers\ValidationController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:ai'])->prefix('api/v1/ai')->name('api.v1.ai.')->group(function (): void {
    Route::post('recitation/assess', [RecitationAssessmentController::class, 'store'])->name('recitation.assess');
    Route::post('recitation/assess-audio', [RecitationAssessmentController::class, 'storeAudio'])->name('recitation.assess-audio');

    // User-facing: flag a recitation as incorrectly assessed
    Route::post('recitation/{validationId}/flag', [ValidationController::class, 'flag'])->name('recitation.flag');

    // Streaming STT: issue a per-session temporary credential for direct WebSocket connection
    Route::post('stt/live-session', [LiveSttController::class, 'createSession'])->name('stt.live-session');
});

// Internal reviewer API (auth:sanctum + internal role middleware, with controller guard as defense-in-depth)
Route::middleware(['auth:sanctum', 'internal'])->prefix('internal/validation')->name('internal.validation.')->group(function (): void {
    Route::get('queue', [ValidationController::class, 'queue'])->name('queue');
    Route::get('{id}', [ValidationController::class, 'show'])->name('show');
    Route::post('{id}/review', [ValidationController::class, 'review'])->name('review');
});

Route::middleware(['auth:sanctum', 'throttle:ai'])->post('api/stt/evaluate', [RecitationAssessmentController::class, 'evaluate'])->name('api.stt.evaluate');
