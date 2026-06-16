<?php

namespace App\Modules\AI\Presentation\Http\Controllers;

use App\Modules\AI\Application\Actions\AssessRecitation;
use App\Modules\AI\Presentation\Http\Requests\AssessRecitationRequest;
use Illuminate\Http\JsonResponse;

class RecitationAssessmentController
{
    public function store(AssessRecitationRequest $request, AssessRecitation $action): JsonResponse
    {
        return response()->json([
            'data' => $action->execute(
                $request->string('target_text')->toString(),
                $request->string('transcript')->toString(),
            ),
        ]);
    }
}
