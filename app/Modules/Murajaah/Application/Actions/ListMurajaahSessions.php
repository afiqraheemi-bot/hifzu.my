<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\Child\Domain\Repositories\ChildRepository;
use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class ListMurajaahSessions
{
    public function __construct(
        private readonly ChildRepository $children,
        private readonly MurajaahSessionRepository $sessions,
    ) {}

    public function execute(string $childId, string $parentId, array $filters, int $perPage): LengthAwarePaginator
    {
        $this->children->findForParent($childId, $parentId);

        return $this->sessions->paginateForChild($childId, $filters, $perPage);
    }
}
