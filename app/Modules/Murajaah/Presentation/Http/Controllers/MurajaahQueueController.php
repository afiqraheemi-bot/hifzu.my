<?php

namespace App\Modules\Murajaah\Presentation\Http\Controllers;

use App\Modules\BankHafazan\Presentation\Http\Resources\MemorizationBankResource;
use App\Modules\Murajaah\Application\Actions\ListDueMurajaah;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class MurajaahQueueController
{
    public function due(Request $request, string $child, ListDueMurajaah $action): AnonymousResourceCollection
    {
        $filters = $request->validate([
            'date' => ['nullable', 'date'],
            'limit' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        return MemorizationBankResource::collection(
            $action->execute($child, $request->user()->id, $filters['date'] ?? null, $filters['limit'] ?? 20),
        );
    }
}
