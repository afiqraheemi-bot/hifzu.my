<?php

namespace App\Modules\Dashboard\Providers;

use App\Modules\Dashboard\Domain\Repositories\DashboardRepository;
use App\Modules\Dashboard\Infrastructure\Repositories\EloquentDashboardRepository;
use Illuminate\Support\ServiceProvider;

class DashboardServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(DashboardRepository::class, EloquentDashboardRepository::class);
    }

    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
