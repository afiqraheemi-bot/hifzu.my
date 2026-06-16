<?php

namespace App\Modules\BankHafazan\Application\Actions;

use App\Modules\BankHafazan\Domain\Repositories\MemorizationBankRepository;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use Illuminate\Database\Eloquent\Collection;

class ListMemorizationBank
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MemorizationBankRepository $bank,
    ) {}

    public function execute(string $childId, string $userId, ?string $status): Collection
    {
        $this->children->findForParent($childId, $userId);

        return $this->bank->allForChild($childId, $status);
    }
}
