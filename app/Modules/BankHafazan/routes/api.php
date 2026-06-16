<?php

use App\Modules\BankHafazan\Presentation\Http\Controllers\MemorizationBankController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->prefix('api/v1')->name('api.v1.bank-hafazan.')->group(function (): void {
    Route::get('children/{child}/bank-hafazan', [MemorizationBankController::class, 'index'])->name('index');
});
