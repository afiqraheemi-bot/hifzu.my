<?php

namespace App\Modules\AI\Providers;

use App\Modules\AI\Application\Contracts\StreamingSttProvider;
use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Contracts\TajwidAssessmentService;
use App\Modules\AI\Application\Services\AdvisoryTajwidAssessmentService;
use App\Modules\AI\Infrastructure\Stt\DeepgramFileSttProvider;
use App\Modules\AI\Infrastructure\Stt\DeepgramStreamingProvider;
use App\Modules\AI\Infrastructure\Stt\GoogleSpeechProvider;
use App\Modules\AI\Infrastructure\Stt\NullSttProvider;
use Illuminate\Support\ServiceProvider;

class AIServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(SttProvider::class, function ($app): SttProvider {
            return match (config('stt.provider')) {
                'deepgram' => $app->make(DeepgramFileSttProvider::class),
                'google' => $app->make(GoogleSpeechProvider::class),
                default => $app->make(NullSttProvider::class),
            };
        });

        $this->app->bind(StreamingSttProvider::class, function ($app): StreamingSttProvider {
            return match (config('stt.streaming_provider', 'deepgram')) {
                'deepgram' => $app->make(DeepgramStreamingProvider::class),
                default => $app->make(DeepgramStreamingProvider::class),
            };
        });

        $this->app->bind(TajwidAssessmentService::class, AdvisoryTajwidAssessmentService::class);
    }

    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__.'/../routes/api.php');
    }
}
