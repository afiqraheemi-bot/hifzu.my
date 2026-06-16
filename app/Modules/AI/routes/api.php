<?php

use App\Modules\AI\Presentation\Http\Controllers\RecitationAssessmentController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:ai'])->prefix('api/v1/ai')->name('api.v1.ai.')->group(function (): void {
    Route::post('recitation/assess', [RecitationAssessmentController::class, 'store'])->name('recitation.assess');
});
