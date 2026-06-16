<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;

class DeleteMurajaahSession
{
    public function __construct(private readonly MurajaahSessionRepository $sessions) {}

    public function execute(MurajaahSession $session, string $parentId): void
    {
        $this->sessions->delete($session, $parentId);
    }
}
