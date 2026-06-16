<?php

use App\Modules\Child\Presentation\Http\Controllers\ChildController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->prefix('api/v1/children')->name('api.v1.children.')->group(function (): void {
    Route::get('/', [ChildController::class, 'index'])->name('index');
    Route::post('/', [ChildController::class, 'store'])->name('store');
    Route::get('{child}', [ChildController::class, 'show'])->name('show');
    Route::patch('{child}', [ChildController::class, 'update'])->name('update');
    Route::delete('{child}', [ChildController::class, 'destroy'])->name('destroy');
    Route::post('{child}/avatar', [ChildController::class, 'updateAvatar'])->name('avatar');
    Route::post('{child}/convert-to-student', [ChildController::class, 'convertToStudent'])->name('convert-to-student');
});
