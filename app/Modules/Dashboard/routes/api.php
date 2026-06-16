<?php

use App\Modules\Dashboard\Presentation\Http\Controllers\DashboardController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->prefix('api/v1')->name('api.v1.dashboard.')->group(function (): void {
    Route::get('children/{child}/dashboard', [DashboardController::class, 'show'])->name('show');
});
