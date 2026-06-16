<?php

namespace App\Modules\Hafazan\Domain\Repositories;

use App\Modules\Hafazan\Infrastructure\Models\HafazanSession;

interface HafazanSessionRepository
{
    public function create(array $attributes): HafazanSession;

    public function find(string $id): HafazanSession;

    public function complete(HafazanSession $session, array $attributes, array $attempts): HafazanSession;
}
