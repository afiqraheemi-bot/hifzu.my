<?php

namespace App\Modules\AI\Application\Contracts;

use App\Modules\AI\Application\Data\SttTranscription;
use Illuminate\Http\UploadedFile;

interface SttProvider
{
    public function transcribe(UploadedFile $audio): SttTranscription;
}
