<?php

namespace App\Modules\BankHafazan\Providers;

use App\Modules\BankHafazan\Domain\Repositories\MemorizationBankRepository;
use App\Modules\BankHafazan\Infrastructure\Repositories\EloquentMemorizationBankRepository;
use Illuminate\Support\ServiceProvider;

class BankHafazanServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(MemorizationBankRepository::class, EloquentMemorizationBankRepository::class);
    }

    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
