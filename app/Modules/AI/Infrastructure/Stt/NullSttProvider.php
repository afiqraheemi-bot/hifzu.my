<?php

namespace App\Modules\AI\Infrastructure\Stt;

use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Data\SttTranscription;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use Illuminate\Http\UploadedFile;

class NullSttProvider implements SttProvider
{
    public function transcribe(UploadedFile $audio): SttTranscription
    {
        throw SttProviderUnavailableException::disabled();
    }
}
