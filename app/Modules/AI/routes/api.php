<?php

use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:ai'])->prefix('api/v1/ai')->name('api.v1.ai.')->group(function (): void {
    // Recitation assessment and personalized recommendation routes are registered here.
});
