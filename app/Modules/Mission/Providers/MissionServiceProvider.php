<?php

namespace App\Modules\Mission\Providers;

use App\Modules\Mission\Domain\Policies\MissionPolicy;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Infrastructure\Models\Mission;
use App\Modules\Mission\Infrastructure\Repositories\EloquentMissionRepository;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class MissionServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(MissionRepository::class, EloquentMissionRepository::class);
    }

    public function boot(): void
    {
        Gate::policy(Mission::class, MissionPolicy::class);
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
