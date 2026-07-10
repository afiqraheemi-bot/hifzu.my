<?php

namespace App\Providers;

use App\Modules\AI\Providers\AIServiceProvider;
use App\Modules\Auth\Providers\AuthServiceProvider;
use App\Modules\BankHafazan\Providers\BankHafazanServiceProvider;
use App\Modules\Child\Providers\ChildServiceProvider;
use App\Modules\Dashboard\Providers\DashboardServiceProvider;
use App\Modules\Hafazan\Providers\HafazanServiceProvider;
use App\Modules\Mission\Providers\MissionServiceProvider;
use App\Modules\Murajaah\Providers\MurajaahServiceProvider;
use App\Modules\Pilot\Providers\PilotServiceProvider;
use App\Modules\Subscription\Providers\SubscriptionServiceProvider;
use Illuminate\Support\AggregateServiceProvider;

class ModulesServiceProvider extends AggregateServiceProvider
{
    protected $providers = [
        AuthServiceProvider::class,
        AIServiceProvider::class,
        ChildServiceProvider::class,
        MissionServiceProvider::class,
        HafazanServiceProvider::class,
        BankHafazanServiceProvider::class,
        MurajaahServiceProvider::class,
        DashboardServiceProvider::class,
        PilotServiceProvider::class,
        SubscriptionServiceProvider::class,
    ];
}
