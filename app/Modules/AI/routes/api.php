<?php

use App\Modules\AI\Presentation\Http\Controllers\RecitationAssessmentController;
use App\Modules\AI\Presentation\Http\Controllers\ValidationController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:ai'])->prefix('api/v1/ai')->name('api.v1.ai.')->group(function (): void {
    Route::post('recitation/assess', [RecitationAssessmentController::class, 'store'])->name('recitation.assess');
    Route::post('recitation/assess-audio', [RecitationAssessmentController::class, 'storeAudio'])->name('recitation.assess-audio');
    Route::get('recitation/debug/latest-audio', [RecitationAssessmentController::class, 'downloadLatestDebugAudio'])->name('recitation.debug.latest-audio');

    // User-facing: flag a recitation as incorrectly assessed
    Route::post('recitation/{validationId}/flag', [ValidationController::class, 'flag'])->name('recitation.flag');
});

// Internal reviewer API (auth:sanctum + role=internal enforced in controller)
Route::middleware(['auth:sanctum'])->prefix('internal/validation')->name('internal.validation.')->group(function (): void {
    Route::get('queue', [ValidationController::class, 'queue'])->name('queue');
    Route::get('{id}', [ValidationController::class, 'show'])->name('show');
    Route::post('{id}/review', [ValidationController::class, 'review'])->name('review');
});

Route::middleware(['auth:sanctum', 'throttle:ai'])->post('api/stt/evaluate', [RecitationAssessmentController::class, 'evaluate'])->name('api.stt.evaluate');

Route::get('api/debug/audio/latest', [RecitationAssessmentController::class, 'downloadLatestDebugAudio'])->name('api.debug.audio.latest');
