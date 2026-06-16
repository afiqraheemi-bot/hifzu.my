<?php

use App\Modules\Murajaah\Presentation\Http\Controllers\MurajaahQueueController;
use App\Modules\Murajaah\Presentation\Http\Controllers\MurajaahSessionController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->prefix('api/v1')->name('api.v1.murajaah.')->group(function (): void {
    Route::get('children/{child}/murajaah/due', [MurajaahQueueController::class, 'due'])->name('due');

    Route::get('children/{child}/murajaah/sessions', [MurajaahSessionController::class, 'index'])
        ->name('sessions.index');
    Route::post('children/{child}/murajaah/sessions', [MurajaahSessionController::class, 'store'])
        ->name('sessions.store');
    Route::get('murajaah/sessions/{session}', [MurajaahSessionController::class, 'show'])
        ->name('sessions.show');
    Route::patch('murajaah/sessions/{session}', [MurajaahSessionController::class, 'update'])
        ->name('sessions.update');
    Route::delete('murajaah/sessions/{session}', [MurajaahSessionController::class, 'destroy'])
        ->name('sessions.destroy');
    Route::post('murajaah/sessions/{session}/complete', [MurajaahSessionController::class, 'complete'])
        ->name('sessions.complete');
});
