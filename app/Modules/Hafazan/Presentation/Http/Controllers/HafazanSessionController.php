<?php

namespace App\Modules\Hafazan\Presentation\Http\Controllers;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Hafazan\Application\Actions\CompleteHafazanSession;
use App\Modules\Hafazan\Application\Actions\StartHafazanSession;
use App\Modules\Hafazan\Domain\Repositories\HafazanSessionRepository;
use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;
use App\Modules\Hafazan\Presentation\Http\Requests\CompleteHafazanSessionRequest;
use App\Modules\Hafazan\Presentation\Http\Requests\StartHafazanSessionRequest;
use App\Modules\Hafazan\Presentation\Http\Resources\HafazanSessionResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class HafazanSessionController
{
    public function store(
        StartHafazanSessionRequest $request,
        string $child,
        ChildRepository $children,
        StartHafazanSession $action,
    ): JsonResponse {
        $childModel = $children->findForParent($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('create', [HafazanSession::class, $childModel]);
        $session = $action->execute($child, $request->user()->id, $request->validated());

        return (new HafazanSessionResource($session))->response()->setStatusCode(201);
    }

    public function show(
        Request $request,
        string $session,
        HafazanSessionRepository $sessions,
    ): HafazanSessionResource {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('view', $model);

        return new HafazanSessionResource($model);
    }

    public function complete(
        CompleteHafazanSessionRequest $request,
        string $session,
        HafazanSessionRepository $sessions,
        CompleteHafazanSession $action,
    ): HafazanSessionResource {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('complete', $model);

        return new HafazanSessionResource(
            $action->execute($model, $request->user()->id, $request->validated()),
        );
    }
}
