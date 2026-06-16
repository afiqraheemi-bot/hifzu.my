<?php

namespace App\Modules\Child\Providers;

use App\Modules\Child\Domain\Policies\ChildPolicy;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Child\Infrastructure\Repositories\EloquentChildRepository;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class ChildServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(ChildRepository::class, EloquentChildRepository::class);
    }

    public function boot(): void
    {
        Gate::policy(Child::class, ChildPolicy::class);
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
