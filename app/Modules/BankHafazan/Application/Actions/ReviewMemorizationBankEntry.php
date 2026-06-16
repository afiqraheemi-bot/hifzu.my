<?php

namespace App\Modules\BankHafazan\Application\Actions;

use App\Modules\BankHafazan\Domain\Repositories\MemorizationBankRepository;
use App\Modules\BankHafazan\Domain\Services\SpacedRepetitionEngine;
use App\Modules\BankHafazan\Infrastructure\Models\MemorizationBank;

class ReviewMemorizationBankEntry
{
    public function __construct(
        private readonly MemorizationBankRepository $bank,
        private readonly SpacedRepetitionEngine $engine,
    ) {}

    public function execute(
        string $childId,
        string $ayahId,
        bool $recalled,
        int $mistakesCount,
        string $userId,
        ?string $hafazanSessionId = null,
    ): MemorizationBank {
        $entry = $this->bank->firstOrNewForChildAndAyah($childId, $ayahId);
        $attributes = $this->engine->review($entry, $recalled, $mistakesCount);

        if ($hafazanSessionId !== null) {
            $attributes['latest_hafazan_session_id'] = $hafazanSessionId;
        }

        return $this->bank->save($entry, $attributes, $userId);
    }
}
