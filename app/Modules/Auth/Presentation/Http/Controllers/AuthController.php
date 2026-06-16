<?php

namespace App\Modules\Auth\Presentation\Http\Controllers;

use App\Modules\Auth\Application\Actions\DeleteAccount;
use App\Modules\Auth\Application\Actions\ForgotPassword;
use App\Modules\Auth\Application\Actions\LoginParent;
use App\Modules\Auth\Application\Actions\RegisterParent;
use App\Modules\Auth\Application\Actions\RegisterStudent;
use App\Modules\Auth\Application\Actions\ResetPassword;
use App\Modules\Auth\Application\Actions\UpdateProfile;
use App\Modules\Auth\Application\DTOs\AuthResult;
use App\Modules\Auth\Presentation\Http\Requests\ForgotPasswordRequest;
use App\Modules\Auth\Presentation\Http\Requests\LoginRequest;
use App\Modules\Auth\Presentation\Http\Requests\RegisterParentRequest;
use App\Modules\Auth\Presentation\Http\Requests\RegisterStudentRequest;
use App\Modules\Auth\Presentation\Http\Requests\ResetPasswordRequest;
use App\Modules\Auth\Presentation\Http\Requests\UpdateProfileRequest;
use App\Modules\Auth\Presentation\Http\Resources\UserResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AuthController
{
    public function register(RegisterParentRequest $request, RegisterParent $action): JsonResponse
    {
        $data = $request->safe()->except(['password_confirmation', 'device_name']);
        $result = $action->execute($data, $request->string('device_name')->toString());

        return $this->authResponse($result, 201);
    }

    public function registerStudent(RegisterStudentRequest $request, RegisterStudent $action): JsonResponse
    {
        $data = $request->safe()->except(['password_confirmation', 'device_name']);
        $result = $action->execute($data, $request->string('device_name')->toString());

        return $this->authResponse($result, 201);
    }

    public function login(LoginRequest $request, LoginParent $action): JsonResponse
    {
        $result = $action->execute(
            $request->string('email')->toString(),
            $request->string('password')->toString(),
            $request->string('device_name')->toString(),
        );

        return $this->authResponse($result);
    }

    public function me(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    public function updateProfile(UpdateProfileRequest $request, UpdateProfile $action): UserResource
    {
        return new UserResource($action->execute($request->user(), $request->validated()));
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(status: 204);
    }

    public function destroyAccount(Request $request, DeleteAccount $action): JsonResponse
    {
        $action->execute($request->user());

        return response()->json(status: 204);
    }

    public function forgotPassword(ForgotPasswordRequest $request, ForgotPassword $action): JsonResponse
    {
        $action->execute($request->string('email')->toString());

        return response()->json([
            'message' => 'If an account exists for this email, a password reset code has been sent.',
        ]);
    }

    public function resetPassword(ResetPasswordRequest $request, ResetPassword $action): JsonResponse
    {
        $action->execute($request->only('email', 'password', 'password_confirmation', 'token'));

        return response()->json([
            'message' => 'Your password has been reset.',
        ]);
    }

    private function authResponse(AuthResult $result, int $status = 200): JsonResponse
    {
        return response()->json([
            'data' => [
                'user' => (new UserResource($result->user))->resolve(),
                'token' => $result->token,
                'token_type' => 'Bearer',
            ],
        ], $status);
    }
}
