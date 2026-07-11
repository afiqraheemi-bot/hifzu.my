<?php

namespace Tests\Unit;

use App\Modules\AI\Infrastructure\Stt\DeepgramFileSttProvider;
use App\Modules\AI\Infrastructure\Stt\GoogleSpeechProvider;
use Illuminate\Http\Client\Factory as HttpFactory;
use Illuminate\Http\Client\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class SttProviderParsingTest extends TestCase
{
    public function test_deepgram_response_parsing_maps_transcript_confidence_and_word_timestamps(): void
    {
        $provider = new DeepgramFileSttProvider(new HttpFactory);

        $transcription = $provider->parseResponse([
            'metadata' => ['duration' => 2.4],
            'results' => [
                'channels' => [[
                    'alternatives' => [[
                        'transcript' => 'قل هو الله احد',
                        'confidence' => 0.94,
                        'words' => [
                            ['word' => 'قل', 'start' => 0.1, 'end' => 0.3, 'confidence' => 0.95],
                            ['word' => 'هو', 'start' => 0.35, 'end' => 0.55, 'confidence' => 0.93],
                        ],
                    ]],
                ]],
            ],
        ]);

        $this->assertSame('قل هو الله احد', $transcription->transcript);
        $this->assertSame(0.94, $transcription->confidence);
        $this->assertSame(2400, $transcription->durationMs);
        $this->assertSame('قل', $transcription->words[0]->text);
        $this->assertSame(100, $transcription->words[0]->startMs());
        $this->assertSame(300, $transcription->words[0]->endMs());
    }

    public function test_google_response_parsing_maps_offsets_to_seconds(): void
    {
        $provider = new GoogleSpeechProvider;

        $transcription = $provider->parseResponse([
            'results' => [[
                'alternatives' => [[
                    'transcript' => 'الله الصمد',
                    'confidence' => 0.91,
                    'words' => [
                        ['word' => 'الله', 'startOffset' => '0.500s', 'endOffset' => '0.900s', 'confidence' => 0.92],
                    ],
                ]],
            ]],
        ]);

        $this->assertSame('الله الصمد', $transcription->transcript);
        $this->assertSame(0.91, $transcription->confidence);
        $this->assertSame(500, $transcription->words[0]->startMs());
        $this->assertSame(900, $transcription->words[0]->endMs());
    }

    public function test_deepgram_transcribe_uses_token_authorization_header(): void
    {
        config([
            'stt.deepgram.api_key' => 'dg_test_key_1234567890',
            'stt.deepgram.endpoint' => 'https://api.deepgram.com/v1/listen',
            'stt.deepgram.model' => 'nova-3',
            'stt.deepgram.language' => 'ar',
        ]);

        Http::fake([
            'api.deepgram.com/*' => Http::response([
                'metadata' => ['duration' => 1.2],
                'results' => [
                    'channels' => [[
                        'alternatives' => [[
                            'transcript' => 'قل هو الله احد',
                            'confidence' => 0.93,
                            'words' => [
                                ['word' => 'قل', 'start' => 0.0, 'end' => 0.2, 'confidence' => 0.91],
                            ],
                        ]],
                    ]],
                ],
            ]),
        ]);

        $provider = new DeepgramFileSttProvider(app(HttpFactory::class));
        $provider->transcribe(UploadedFile::fake()->create('recitation.pcm', 16, 'audio/pcm'));

        Http::assertSent(function (Request $request): bool {
            return $request->hasHeader('Authorization', 'Token dg_test_key_1234567890')
                && ! str_starts_with($request->header('Authorization')[0] ?? '', 'Bearer ')
                && str_contains($request->url(), 'alternatives=1')
                && str_contains($request->url(), 'encoding=linear16')
                && $request->hasHeader('Content-Type', 'audio/pcm');
        });
    }

    public function test_deepgram_transcribe_sends_wav_without_raw_pcm_encoding_parameters(): void
    {
        config([
            'stt.deepgram.api_key' => 'dg_test_key_1234567890',
            'stt.deepgram.endpoint' => 'https://api.deepgram.com/v1/listen',
            'stt.deepgram.model' => 'nova-3',
            'stt.deepgram.language' => 'ar',
        ]);

        Http::fake([
            'api.deepgram.com/*' => Http::response([
                'metadata' => ['duration' => 1.2],
                'results' => [
                    'channels' => [[
                        'alternatives' => [[
                            'transcript' => 'قل هو الله احد',
                            'confidence' => 0.93,
                            'words' => [],
                        ]],
                    ]],
                ],
            ]),
        ]);

        $provider = new DeepgramFileSttProvider(app(HttpFactory::class));
        $provider->transcribe(UploadedFile::fake()->create('recitation.wav', 16, 'audio/wav'));

        Http::assertSent(function (Request $request): bool {
            return $request->hasHeader('Authorization', 'Token dg_test_key_1234567890')
                && $request->hasHeader('Content-Type', 'audio/wav')
                && ! str_contains($request->url(), 'encoding=linear16')
                && ! str_contains($request->url(), 'sample_rate=16000')
                && ! str_contains($request->url(), 'channels=1');
        });
    }
}
