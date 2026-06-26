<?php

namespace App\Modules\AI\Application\Exceptions;

use RuntimeException;

class SttProviderUnavailableException extends RuntimeException
{
    public static function disabled(): self
    {
        return new self('Backend STT provider is not configured.');
    }
}
