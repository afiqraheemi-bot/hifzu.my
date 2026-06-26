<?php

namespace App\Modules\Pilot\Providers;

use Illuminate\Support\ServiceProvider;

class PilotServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__ . '/../routes/api.php');
    }
}
