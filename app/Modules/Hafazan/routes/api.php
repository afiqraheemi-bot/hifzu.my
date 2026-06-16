<?php

use App\Modules\Hafazan\Presentation\Http\Controllers\HafazanSessionController;
use App\Modules\Hafazan\Presentation\Http\Controllers\QuranController;
use Illuminate\Support\Facades\Route;

Route::prefix('api/v1')->name('api.v1.hafazan.')->group(function (): void {
    Route::get('surahs', [QuranController::class, 'surahs'])->name('surahs.index');
    Route::get('surahs/{surah}/ayahs', [QuranController::class, 'ayahs'])->name('surahs.ayahs.index');
});

Route::middleware('auth:sanctum')->prefix('api/v1')->name('api.v1.hafazan.')->group(function (): void {
    Route::post('children/{child}/hafazan/sessions', [HafazanSessionController::class, 'store'])
        ->name('sessions.store');
    Route::get('hafazan/sessions/{session}', [HafazanSessionController::class, 'show'])
        ->name('sessions.show');
    Route::post('hafazan/sessions/{session}/complete', [HafazanSessionController::class, 'complete'])
        ->name('sessions.complete');
});
