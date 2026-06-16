<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\BankHafazan\Domain\Repositories\MemorizationBankRepository;
use App\Modules\Child\Domain\Repositories\ChildRepository;
use Illuminate\Database\Eloquent\Collection;

class ListDueMurajaah
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MemorizationBankRepository $bank,
    ) {}

    public function execute(string $childId, string $parentId, ?string $date, int $limit): Collection
    {
        $this->children->findForParent($childId, $parentId);

        return $this->bank->dueForChild($childId, $date, $limit);
    }
}
