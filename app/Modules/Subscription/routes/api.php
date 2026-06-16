<?php

use Illuminate\Support\Facades\Route;

Route::prefix('api/v1/subscription')->name('api.v1.subscription.')->group(function (): void {
    // Public plans, authenticated billing, and provider webhook routes are registered here.
});
