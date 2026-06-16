<?php

namespace App\Modules\Mission\Presentation\Http\Controllers;

use App\Modules\Mission\Application\Actions\CancelMission;
use App\Modules\Mission\Application\Actions\GetActiveMission;
use App\Modules\Mission\Application\Actions\ListMissions;
use App\Modules\Mission\Application\Actions\ListMissionSurahAvailability;
use App\Modules\Mission\Application\Actions\SelectMission;
use App\Modules\Mission\Application\Actions\StartMission;
use App\Modules\Mission\Application\Actions\UpdateMission;
use App\Modules\Mission\Domain\Repositories\MissionRepository;
use App\Modules\Mission\Presentation\Http\Requests\SelectMissionRequest;
use App\Modules\Mission\Presentation\Http\Requests\UpdateMissionRequest;
use App\Modules\Mission\Presentation\Http\Resources\MissionResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\Gate;

class MissionController
{
    public function surahAvailability(
        Request $request,
        string $child,
        ListMissionSurahAvailability $action,
    ): JsonResponse {
        return response()->json([
            'data' => $action->execute($child, $request->user()->id),
        ]);
    }

    public function index(Request $request, string $child, ListMissions $action): AnonymousResourceCollection
    {
        return MissionResource::collection($action->execute($child, $request->user()->id));
    }

    public function store(SelectMissionRequest $request, string $child, SelectMission $action): JsonResponse
    {
        $mission = $action->execute($child, $request->user()->id, $request->validated());

        return (new MissionResource($mission))->response()->setStatusCode(201);
    }

    public function active(Request $request, string $child, GetActiveMission $action): MissionResource|JsonResponse
    {
        $mission = $action->execute($child, $request->user()->id);

        return $mission
            ? new MissionResource($mission)
            : response()->json(['message' => 'No active mission found.'], 404);
    }

    public function start(
        Request $request,
        string $child,
        string $mission,
        MissionRepository $missions,
        StartMission $action,
    ): MissionResource {
        $model = $missions->findForChild($mission, $child);
        Gate::forUser($request->user())->authorize('start', $model);

        return new MissionResource($action->execute($child, $mission, $request->user()->id));
    }

    public function update(
        UpdateMissionRequest $request,
        string $child,
        string $mission,
        MissionRepository $missions,
        UpdateMission $action,
    ): MissionResource {
        $model = $missions->findForChild($mission, $child);
        Gate::forUser($request->user())->authorize('update', $model);

        return new MissionResource($action->execute($model, $request->validated(), $request->user()->id));
    }

    public function cancel(
        Request $request,
        string $child,
        string $mission,
        MissionRepository $missions,
        CancelMission $action,
    ): MissionResource {
        $model = $missions->findForChild($mission, $child);
        Gate::forUser($request->user())->authorize('update', $model);

        return new MissionResource($action->execute($model, $request->user()->id));
    }
}
