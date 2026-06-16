<?php

namespace App\Modules\Child\Presentation\Http\Controllers;

use App\Modules\Auth\Presentation\Http\Resources\UserResource;
use App\Modules\Child\Application\Actions\ConvertChildToStudent;
use App\Modules\Child\Application\Actions\CreateChild;
use App\Modules\Child\Application\Actions\DeleteChild;
use App\Modules\Child\Application\Actions\GetChild;
use App\Modules\Child\Application\Actions\ListChildren;
use App\Modules\Child\Application\Actions\UpdateChild;
use App\Modules\Child\Application\Actions\UpdateChildAvatar;
use App\Modules\Child\Infrastructure\Models\Child;
use App\Modules\Child\Presentation\Http\Requests\ConvertChildToStudentRequest;
use App\Modules\Child\Presentation\Http\Requests\StoreChildRequest;
use App\Modules\Child\Presentation\Http\Requests\UpdateChildAvatarRequest;
use App\Modules\Child\Presentation\Http\Requests\UpdateChildRequest;
use App\Modules\Child\Presentation\Http\Resources\ChildResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpFoundation\Response;

class ChildController
{
    public function index(Request $request, ListChildren $action): AnonymousResourceCollection
    {
        Gate::forUser($request->user())->authorize('viewAny', Child::class);

        return ChildResource::collection($action->execute($request->user()->id));
    }

    public function store(StoreChildRequest $request, CreateChild $action): JsonResponse
    {
        Gate::forUser($request->user())->authorize('create', Child::class);
        $child = $action->execute($request->user()->id, $request->validated());

        return (new ChildResource($child))->response()->setStatusCode(201);
    }

    public function show(Request $request, string $child, GetChild $action): ChildResource
    {
        $model = $action->execute($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('view', $model);

        return new ChildResource($model);
    }

    public function update(
        UpdateChildRequest $request,
        string $child,
        GetChild $getChild,
        UpdateChild $action,
    ): ChildResource {
        $model = $getChild->execute($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('update', $model);

        return new ChildResource($action->execute($child, $request->user()->id, $request->validated()));
    }

    public function updateAvatar(
        UpdateChildAvatarRequest $request,
        string $child,
        GetChild $getChild,
        UpdateChildAvatar $action,
    ): ChildResource {
        $model = $getChild->execute($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('update', $model);

        return new ChildResource($action->execute($model, $request->file('avatar'), $request->user()->id));
    }

    public function destroy(
        Request $request,
        string $child,
        GetChild $getChild,
        DeleteChild $action,
    ): Response {
        $model = $getChild->execute($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('delete', $model);
        $action->execute($child, $request->user()->id);

        return response()->noContent();
    }

    public function convertToStudent(
        ConvertChildToStudentRequest $request,
        string $child,
        GetChild $getChild,
        ConvertChildToStudent $action,
    ): JsonResponse {
        $model = $getChild->execute($child, $request->user()->id);
        Gate::forUser($request->user())->authorize('update', $model);

        $data = $request->safe()->except(['password_confirmation', 'device_name']);
        $result = $action->execute($child, $request->user()->id, $data, $request->string('device_name')->toString());

        return response()->json([
            'data' => [
                'user' => (new UserResource($result->user))->resolve(),
                'token' => $result->token,
                'token_type' => 'Bearer',
                'child' => (new ChildResource($model->refresh()))->resolve(),
            ],
        ], 201);
    }
}
