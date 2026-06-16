<?php

namespace App\Modules\Hafazan\Providers;

use App\Modules\Hafazan\Domain\Policies\HafazanSessionPolicy;
use App\Modules\Hafazan\Domain\Repositories\HafazanSessionRepository;
use App\Modules\Hafazan\Domain\Repositories\QuranRepository;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Hafazan\Infrastructure\Repositories\EloquentHafazanSessionRepository;
use App\Modules\Hafazan\Infrastructure\Repositories\EloquentQuranRepository;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class HafazanServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(QuranRepository::class, EloquentQuranRepository::class);
        $this->app->bind(HafazanSessionRepository::class, EloquentHafazanSessionRepository::class);
    }

    public function boot(): void
    {
        Gate::policy(HafazanSession::class, HafazanSessionPolicy::class);
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
