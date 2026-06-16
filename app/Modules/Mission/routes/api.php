<?php

use App\Modules\Mission\Presentation\Http\Controllers\MissionController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->prefix('api/v1/children/{child}/missions')->name('api.v1.missions.')->group(function (): void {
    Route::get('surah-availability', [MissionController::class, 'surahAvailability'])->name('surah-availability');
    Route::get('/', [MissionController::class, 'index'])->name('index');
    Route::post('/', [MissionController::class, 'store'])->name('store');
    Route::get('active', [MissionController::class, 'active'])->name('active');
    Route::patch('{mission}', [MissionController::class, 'update'])->name('update');
    Route::post('{mission}/start', [MissionController::class, 'start'])->name('start');
    Route::post('{mission}/cancel', [MissionController::class, 'cancel'])->name('cancel');
});
