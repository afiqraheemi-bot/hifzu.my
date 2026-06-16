<?php

namespace App\Modules\Murajaah\Application\Actions;

use App\Modules\Murajaah\Domain\Repositories\MurajaahSessionRepository;
use App\Modules\Murajaah\Infrastructure\Models\MurajaahSession;

class UpdateMurajaahSession
{
    public function __construct(private readonly MurajaahSessionRepository $sessions) {}

    public function execute(MurajaahSession $session, string $parentId, array $attributes): MurajaahSession
    {
        return $this->sessions->update($session, [
            ...$attributes,
            'updated_by' => $parentId,
        ]);
    }
}
