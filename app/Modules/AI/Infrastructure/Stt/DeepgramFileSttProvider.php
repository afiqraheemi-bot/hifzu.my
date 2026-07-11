<?php

namespace App\Modules\AI\Infrastructure\Stt;

use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Data\SttTranscription;
use App\Modules\AI\Application\Data\SttWord;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use Illuminate\Http\Client\Factory as HttpFactory;
use Illuminate\Http\Client\Response;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Log;

class DeepgramFileSttProvider implements SttProvider
{
    public function __construct(
        private readonly HttpFactory $http,
    ) {}

    public function transcribe(UploadedFile $audio): SttTranscription
    {
        $apiKey = config('stt.deepgram.api_key');
        if (! is_string($apiKey) || trim($apiKey) === '') {
            throw new SttProviderUnavailableException('Deepgram API key is not configured.');
        }

        $alternatives = max(1, min(1, (int) config('stt.deepgram.alternatives', 1)));
        $extension = strtolower($audio->getClientOriginalExtension() ?: '');
        $clientMime = strtolower($audio->getClientMimeType() ?: '');
        $detectedMime = strtolower($audio->getMimeType() ?: '');
        $isPcm = $extension === 'pcm'
            || $audio->getMimeType() === 'audio/pcm'
            || $audio->getClientMimeType() === 'audio/pcm';
        $isWav = in_array($extension, ['wav', 'wave'], true)
            || in_array($clientMime, ['audio/wav', 'audio/wave', 'audio/x-wav', 'audio/vnd.wave'], true)
            || in_array($detectedMime, ['audio/wav', 'audio/wave', 'audio/x-wav', 'audio/vnd.wave'], true);
        $isWebm = $extension === 'webm'
            || str_starts_with($clientMime, 'audio/webm')
            || str_starts_with($detectedMime, 'audio/webm');
        $contentType = match (true) {
            $isPcm => 'audio/pcm',
            $isWav => 'audio/wav',
            $isWebm => $audio->getClientMimeType() ?: 'audio/webm',
            default => $audio->getClientMimeType() ?: ($audio->getMimeType() ?: 'application/octet-stream'),
        };

        $query = array_filter([
            'model' => config('stt.deepgram.model', 'nova-3'),
            'language' => config('stt.deepgram.language', 'ar'),
            'smart_format' => 'false',
            'punctuate' => 'false',
            'alternatives' => (string) $alternatives,
        ]);

        if ($isPcm) {
            $query['encoding'] = 'linear16';
            $query['sample_rate'] = '16000';
            $query['channels'] = '1';
        }

        $endpoint = config('stt.deepgram.endpoint', 'https://api.deepgram.com/v1/listen').'?'.http_build_query($query);

        Log::debug('Deepgram STT request', [
            'active_provider' => 'deepgram',
            'deepgram_request_sent' => true,
            'endpoint' => config('stt.deepgram.endpoint', 'https://api.deepgram.com/v1/listen'),
            'model' => config('stt.deepgram.model', 'nova-3'),
            'language' => config('stt.deepgram.language', 'ar'),
            'alternatives' => $alternatives,
            'api_key_masked' => $this->maskedKey($apiKey),
            'auth_scheme' => 'Token',
            'content_type' => $contentType,
            'client_content_type' => $audio->getClientMimeType(),
            'client_extension' => $audio->getClientOriginalExtension(),
            'audio_format' => $isPcm ? 'pcm' : ($isWav ? 'wav' : ($isWebm ? 'webm' : 'unknown')),
            'query' => $query,
            'audio_size_bytes' => $audio->getSize(),
        ]);

        $response = $this->http
            ->withHeader('Authorization', 'Token '.trim($apiKey))
            ->withHeaders(['Content-Type' => $contentType])
            ->withBody(file_get_contents($audio->getRealPath()) ?: '', $contentType)
            ->post($endpoint);

        if ($response->failed()) {
            Log::warning('Deepgram STT rejected request', [
                'active_provider' => 'deepgram',
                'deepgram_response_received' => true,
                'deepgram_status_code' => $response->status(),
                'deepgram_error_body' => $this->safeBody($response),
                'content_type' => $contentType,
                'client_content_type' => $audio->getClientMimeType(),
                'client_extension' => $audio->getClientOriginalExtension(),
                'audio_size_bytes' => $audio->getSize(),
            ]);
        }

        $response->throw();

        $payload = $response->json();
        $transcription = $this->parseResponse(is_array($payload) ? $payload : []);

        Log::debug('Deepgram STT response', [
            'active_provider' => 'deepgram',
            'deepgram_response_received' => true,
            'deepgram_status_code' => $response->status(),
            'deepgram_status' => $response->status(),
            'transcript' => $transcription->transcript,
            'deepgram_transcript' => $transcription->transcript,
            'words_count' => count($transcription->words),
            'deepgram_words_count' => count($transcription->words),
            'average_confidence' => $this->averageConfidence($transcription),
            'transcript_confidence' => $transcription->confidence,
            'deepgram_confidence' => $transcription->confidence,
            'audio_duration_ms' => $transcription->durationMs,
            'channels_count' => count($payload['results']['channels'] ?? []),
            'raw_duration_seconds' => $payload['metadata']['duration'] ?? null,
            'empty_transcript' => trim($transcription->transcript) === '',
        ]);

        return $transcription;
    }

    public function parseResponse(array $payload): SttTranscription
    {
        $alternative = $payload['results']['channels'][0]['alternatives'][0] ?? [];
        $words = array_map(
            fn (array $word): SttWord => new SttWord(
                text: (string) ($word['word'] ?? $word['punctuated_word'] ?? ''),
                start: isset($word['start']) ? (float) $word['start'] : null,
                end: isset($word['end']) ? (float) $word['end'] : null,
                confidence: isset($word['confidence']) ? (float) $word['confidence'] : null,
            ),
            array_values(array_filter($alternative['words'] ?? [], 'is_array')),
        );

        $alternatives = [];
        foreach (($payload['results']['channels'][0]['alternatives'] ?? []) as $item) {
            if (! is_array($item)) {
                continue;
            }
            $alternatives[] = [
                'transcript' => (string) ($item['transcript'] ?? ''),
                'confidence' => isset($item['confidence']) ? (float) $item['confidence'] : null,
            ];
        }

        return new SttTranscription(
            transcript: (string) ($alternative['transcript'] ?? ''),
            confidence: isset($alternative['confidence']) ? (float) $alternative['confidence'] : null,
            words: $words,
            alternatives: $alternatives,
            durationMs: isset($payload['metadata']['duration'])
                ? (int) round(((float) $payload['metadata']['duration']) * 1000)
                : null,
            raw: $payload,
        );
    }

    private function averageConfidence(SttTranscription $transcription): ?float
    {
        $confidences = array_values(array_filter(
            array_map(fn (SttWord $word): ?float => $word->confidence, $transcription->words),
            fn (?float $confidence): bool => $confidence !== null,
        ));

        if ($confidences === []) {
            return $transcription->confidence;
        }

        return round(array_sum($confidences) / count($confidences), 4);
    }

    private function maskedKey(string $apiKey): string
    {
        $key = trim($apiKey);
        $length = strlen($key);

        if ($length <= 8) {
            return str_repeat('*', $length);
        }

        return substr($key, 0, 4).'...'.substr($key, -4);
    }

    private function safeBody(Response $response): string
    {
        $body = $response->body();

        return strlen($body) > 2000 ? substr($body, 0, 2000).'...' : $body;
    }
}
