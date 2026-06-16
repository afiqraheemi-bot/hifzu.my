<?php

namespace App\Modules\Murajaah\Providers;

use App\Modules\Murajaah\Domain\Policies\MurajaahSessionPolicy;
use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use App\Modules\Murajaah\Infrastructure\Repositories\EloquentMurajaahSessionRepository;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class MurajaahServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(MurajaahSessionRepository::class, EloquentMurajaahSessionRepository::class);
    }

    public function boot(): void
    {
        Gate::policy(MurajaahSession::class, MurajaahSessionPolicy::class);
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
