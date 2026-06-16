<?php

namespace App\Modules\BankHafazan\Presentation\Http\Controllers;

use App\Modules\BankHafazan\Application\Actions\ListMemorizationBank;
use App\Modules\BankHafazan\Presentation\Http\Resources\MemorizationBankResource;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class MemorizationBankController
{
    public function index(Request $request, string $child, ListMemorizationBank $action): AnonymousResourceCollection
    {
        $filters = $request->validate([
            'status' => ['nullable', 'string', 'in:learning,weak,memorized,mastered'],
        ]);

        return MemorizationBankResource::collection(
            $action->execute($child, $request->user()->id, $filters['status'] ?? null),
        );
    }
}
