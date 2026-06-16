<?php

namespace App\Modules\Murajaah\Presentation\Http\Controllers;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Murajaah\Application\Actions\CompleteMurajaahSession;
use App\Modules\Murajaah\Application\Actions\CreateMurajaahSession;
use App\Modules\Murajaah\Application\Actions\DeleteMurajaahSession;
use App\Modules\Murajaah\Application\Actions\ListMurajaahSessions;
use App\Modules\Murajaah\Application\Actions\UpdateMurajaahSession;
use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;
use App\Modules\Murajaah\Presentation\Http\Requests\CompleteMurajaahSessionRequest;
use App\Modules\Murajaah\Presentation\Http\Requests\CreateMurajaahSessionRequest;
use App\Modules\Murajaah\Presentation\Http\Requests\UpdateMurajaahSessionRequest;
use App\Modules\Murajaah\Presentation\Http\Resources\MurajaahSessionResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;

class MurajaahSessionController
{
    public function index(Request $request, string $child, ListMurajaahSessions $action): AnonymousResourceCollection
    {
        $filters = $request->validate([
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
            'status' => ['nullable', Rule::in(['scheduled', 'in_progress', 'completed', 'abandoned'])],
            'type' => ['nullable', Rule::in(['scheduled', 'manual', 'weak_ayah', 'mission'])],
        ]);

        return MurajaahSessionResource::collection(
            $action->execute($child, $request->user()->id, $filters, $filters['per_page'] ?? 15),
        );
    }

    public function store(
        CreateMurajaahSessionRequest $request,
        string $child,
        ChildRepository $children,
        CreateMurajaahSession $action,
    ): JsonResponse {
        $childModel = $children->findForParent($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('create', [MurajaahSession::class, $childModel]);
        $session = $action->execute($child, $request->user()->id, $request->validated());

        return (new MurajaahSessionResource($session))->response()->setStatusCode(201);
    }

    public function show(Request $request, string $session, MurajaahSessionRepository $sessions): MurajaahSessionResource
    {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('view', $model);

        return new MurajaahSessionResource($model);
    }

    public function update(
        UpdateMurajaahSessionRequest $request,
        string $session,
        MurajaahSessionRepository $sessions,
        UpdateMurajaahSession $action,
    ): MurajaahSessionResource {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('view', $model);
        abort_if(! $model->isModifiable(), 409, 'This revision session can no longer be modified.');

        return new MurajaahSessionResource($action->execute($model, $request->user()->id, $request->validated()));
    }

    public function destroy(
        Request $request,
        string $session,
        MurajaahSessionRepository $sessions,
        DeleteMurajaahSession $action,
    ): JsonResponse {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('view', $model);
        abort_if(! $model->isModifiable(), 409, 'This revision session can no longer be modified.');
        $action->execute($model, $request->user()->id);

        return response()->json(null, 204);
    }

    public function complete(
        CompleteMurajaahSessionRequest $request,
        string $session,
        MurajaahSessionRepository $sessions,
        CompleteMurajaahSession $action,
    ): MurajaahSessionResource {
        $model = $sessions->find($session);
        Gate::forUser($request->user())->authorize('view', $model);
        abort_if(! $model->isModifiable(), 409, 'This revision session can no longer be modified.');

        return new MurajaahSessionResource($action->execute($model, $request->user()->id, $request->validated()));
    }
}
