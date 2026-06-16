<?php

namespace App\Modules\Dashboard\Presentation\Http\Controllers;

use App\Modules\Dashboard\Application\Actions\GetDashboard;
use App\Modules\Dashboard\Presentation\Http\Resources\DashboardResource;
use Illuminate\Http\Request;

class DashboardController
{
    public function show(Request $request, string $child, GetDashboard $action): DashboardResource
    {
        return new DashboardResource($action->execute($child, $request->user()->id));
    }
}
