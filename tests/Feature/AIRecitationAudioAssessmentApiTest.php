<?php

namespace Tests\Feature;

use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Data\SttTranscription;
use App\Modules\AI\Application\Data\SttWord;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AIRecitationAudioAssessmentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_audio_upload_uses_backend_transcript_and_timestamps(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                return new SttTranscription(
                    transcript: 'قل هو الله احد',
                    confidence: 0.96,
                    words: [
                        new SttWord('قل', 0.00, 0.25, 0.98),
                        new SttWord('هو', 0.30, 0.50, 0.95),
                        new SttWord('الله', 0.55, 1.05, 0.97),
                        new SttWord('احد', 1.10, 1.55, 0.94),
                    ],
                    durationMs: 1700,
                );
            }
        });

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'قل هو الله أحد',
            'audio' => UploadedFile::fake()->create('recitation.pcm', 32, 'audio/pcm'),
        ])->assertOk()
            ->assertJsonPath('data.transcript', 'قل هو الله احد')
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonPath('stt.confidence', 0.96)
            ->assertJsonPath('stt.words.0.text', 'قل')
            ->assertJsonPath('stt.words.0.start', 0)
            ->assertJsonStructure(['stt_result_id']);

        $this->assertDatabaseHas('stt_transcription_results', [
            'provider_name' => config('stt.provider') ?: 'none',
            'transcript' => 'قل هو الله احد',
            'audio_duration_ms' => 1700,
        ]);
    }

    public function test_audio_upload_saves_latest_debug_pcm_and_allows_debug_download(): void
    {
        Storage::fake('local');
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                return new SttTranscription(transcript: 'قل هو الله احد', confidence: 0.92);
            }
        });

        $pcm = $this->sinePcm(seconds: 1);
        $wav = $this->wavFromPcm($pcm);

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'قل هو الله أحد',
            'audio' => UploadedFile::fake()->createWithContent('recitation.wav', $wav),
        ])->assertOk();

        Storage::disk('local')->assertExists('debug-audio/latest.pcm');
        Storage::disk('local')->assertExists('debug-audio/latest.wav');
        Storage::disk('local')->assertExists('debug-audio/latest.json');
        $this->assertSame($pcm, Storage::disk('local')->get('debug-audio/latest.pcm'));
        $this->assertSame($wav, Storage::disk('local')->get('debug-audio/latest.wav'));

        $metadata = json_decode(Storage::disk('local')->get('debug-audio/latest.json'), true, flags: JSON_THROW_ON_ERROR);
        $this->assertSame(strlen($wav), $metadata['audio_size_bytes']);
        $this->assertSame(strlen($pcm), $metadata['wav_data_bytes']);
        $this->assertSame('wav', $metadata['audio_format']);
        $this->assertSame('audio/wav', $metadata['content_type']);
        $this->assertSame(1000, $metadata['duration_estimate_ms']);
        $this->assertSame(1000, $metadata['duration_ms']);
        $this->assertSame(16000, $metadata['sample_rate']);
        $this->assertSame(1, $metadata['channels']);
        $this->assertSame('linear16', $metadata['encoding']);
        $this->assertSame(16, $metadata['bit_depth']);
        $this->assertTrue($metadata['wav_header_valid']);
        $this->assertFalse($metadata['appears_silent']);
        $this->assertGreaterThan(0, $metadata['rms_volume']);
        $this->assertGreaterThan(0, $metadata['peak_volume']);

        $this->get('/api/v1/ai/recitation/debug/latest-audio')
            ->assertOk()
            ->assertHeader('X-Audio-Encoding', 'linear16')
            ->assertHeader('X-Audio-Sample-Rate', '16000')
            ->assertHeader('X-Audio-Channels', '1');

        $this->get('/api/debug/audio/latest')
            ->assertOk()
            ->assertHeader('X-Audio-Encoding', 'linear16')
            ->assertHeader('X-Audio-Sample-Rate', '16000')
            ->assertHeader('X-Audio-Channels', '1');
    }

    public function test_audio_upload_low_confidence_recommends_retry_without_false_errors(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                return new SttTranscription(
                    transcript: 'قل الرحمن احد',
                    confidence: 0.32,
                    alternatives: [
                        ['transcript' => 'قل هو الله احد', 'confidence' => 0.30],
                    ],
                );
            }
        });

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'قل هو الله أحد',
            'audio' => UploadedFile::fake()->create('recitation.pcm', 32, 'audio/pcm'),
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'low_confidence')
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'low_confidence_detection');
    }

    public function test_audio_upload_reports_fallback_available_when_provider_is_disabled(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                throw SttProviderUnavailableException::disabled();
            }
        });

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'قل هو الله أحد',
            'audio' => UploadedFile::fake()->create('recitation.pcm', 32, 'audio/pcm'),
        ])->assertStatus(503)
            ->assertJsonPath('fallback_available', true);
    }

    // ── Phase 7: Real-World Recitation Validation ─────────────────────────────
    // Target: "إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ" (An-Nasr 110:1)
    // STT output has no diacritics (as Deepgram would return).

    public function test_v1_perfect_recitation_scores_at_least_95(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                return new SttTranscription(
                    transcript: 'اذا جاء نصر الله والفتح',
                    confidence: 0.95,
                );
            }
        });

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(3))),
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', fn ($v) => $v >= 95.0);
    }

    public function test_v2_missing_first_word_detected_as_error(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // User omits "إذا" (iza)
                return new SttTranscription(
                    transcript: 'جاء نصر الله والفتح',
                    confidence: 0.95,
                );
            }
        });

        $response = $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(2))),
        ])->assertOk()->json();

        $this->assertLessThan(95.0, $response['data']['accuracy_score']);
        $errorTypes = array_column($response['data']['errors'], 'error_type');
        $this->assertContains('missing_word', $errorTypes);
    }

    public function test_v3_missing_last_word_detected_as_error(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // User omits "والفتح"
                return new SttTranscription(
                    transcript: 'اذا جاء نصر الله',
                    confidence: 0.95,
                );
            }
        });

        $response = $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(2))),
        ])->assertOk()->json();

        $this->assertLessThan(95.0, $response['data']['accuracy_score']);
        $errorTypes = array_column($response['data']['errors'], 'error_type');
        $this->assertContains('missing_word', $errorTypes);
    }

    public function test_v4_extra_word_flagged_without_reducing_target_word_accuracy(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // User adds an extra word "بسم" before the ayah
                return new SttTranscription(
                    transcript: 'بسم اذا جاء نصر الله والفتح',
                    confidence: 0.95,
                );
            }
        });

        $response = $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(3))),
        ])->assertOk()->json();

        $allErrors = $response['data']['errors'];
        $errorTypes = array_column($allErrors, 'error_type');
        $this->assertContains('extra_word', $errorTypes);
        // Extra word causes a modest penalty (1 extra word in 5-word ayah → ~83%),
        // NOT a catastrophic 0% (which would mean all ayahs were marked unread).
        $this->assertGreaterThanOrEqual(80.0, $response['data']['accuracy_score']);
    }

    public function test_v5_wrong_word_detected_as_mismatch(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // "نصر" is replaced with a phonetically distant word "الرحمن"
                return new SttTranscription(
                    transcript: 'اذا جاء الرحمن الله والفتح',
                    confidence: 0.95,
                );
            }
        });

        $response = $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(3))),
        ])->assertOk()->json();

        $this->assertLessThan(95.0, $response['data']['accuracy_score']);
        $errorTypes = array_column($response['data']['errors'], 'error_type');
        $hasWordError = in_array('incorrect_word', $errorTypes, true)
            || in_array('incorrect_letter', $errorTypes, true)
            || in_array('missing_word', $errorTypes, true);
        $this->assertTrue($hasWordError, 'Expected a word-level error for wrong word');
    }

    public function test_v6_empty_stt_transcript_returns_503_fallback_not_zero_score(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // Simulates what Deepgram returns for silent/unrecognisable audio
                return new SttTranscription(transcript: '', confidence: 0.0);
            }
        });

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio' => UploadedFile::fake()->createWithContent('r.wav', $this->wavFromPcm($this->sinePcm(3))),
        ])->assertStatus(503)
            ->assertJsonPath('fallback_available', true)
            ->assertJsonPath('empty_transcript', true);
    }

    // ── Phase 8 forensic sample-rate audit tests ─────────────────────────────

    /**
     * Proves: when Flutter sends audio_context_sample_rate=48000 but the WAV
     * header claims 16000, the server logs a FORENSIC mismatch warning and
     * rewrites the header before forwarding to STT.
     */
    public function test_forensic_detects_mismatch_when_flutter_rate_differs_from_wav_header(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $state = new \stdClass();
        $state->capturedSampleRate = null;
        $this->app->bind(SttProvider::class, fn (): SttProvider => new class ($state) implements SttProvider
        {
            public function __construct(private readonly \stdClass $state) {}

            public function transcribe(UploadedFile $audio): SttTranscription
            {
                // Read the WAV header the server actually passed to Deepgram.
                $bytes = file_get_contents($audio->getRealPath()) ?: '';
                if (strlen($bytes) >= 28) {
                    $this->state->capturedSampleRate = unpack('V', substr($bytes, 24, 4))[1];
                }

                return new SttTranscription(
                    transcript: 'اذا جاء نصر الله والفتح',
                    confidence: 0.93,
                );
            }
        });

        // Build WAV that claims 16000 Hz (simulates pre-fix Flutter recording at 48000).
        $pcm = $this->sinePcm(3);          // 3 s of 440 Hz at 16 kHz sample rate
        $wavHeader16k = $this->wavFromPcm($pcm);

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text'              => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio'                    => UploadedFile::fake()->createWithContent('r.wav', $wavHeader16k),
            'audio_context_sample_rate' => 48000,   // ← Flutter AudioContext says 48 kHz
        ])->assertOk();

        // The WAV header passed to STT must now claim 48000, not 16000.
        $this->assertSame(48000, $state->capturedSampleRate, 'Server must rewrite WAV header from 16000 to 48000 when mismatch detected');

        // Repaired WAV must be saved for offline inspection.
        $this->assertTrue(
            Storage::disk('local')->exists('debug/last_recitation_repaired.wav'),
            'Repaired WAV must be saved to debug/last_recitation_repaired.wav',
        );
    }

    /**
     * Proves: when flutter_rate matches WAV header, no repair happens.
     * STT receives the original file unchanged.
     */
    public function test_forensic_no_repair_when_flutter_rate_matches_wav_header(): void
    {
        Sanctum::actingAs(User::factory()->create());
        Storage::disk('local')->delete('debug/last_recitation_repaired.wav');

        $state = new \stdClass();
        $state->capturedSampleRate = null;
        $this->app->bind(SttProvider::class, fn (): SttProvider => new class ($state) implements SttProvider
        {
            public function __construct(private readonly \stdClass $state) {}

            public function transcribe(UploadedFile $audio): SttTranscription
            {
                $bytes = file_get_contents($audio->getRealPath()) ?: '';
                if (strlen($bytes) >= 28) {
                    $this->state->capturedSampleRate = unpack('V', substr($bytes, 24, 4))[1];
                }

                return new SttTranscription(
                    transcript: 'اذا جاء نصر الله والفتح',
                    confidence: 0.93,
                );
            }
        });

        $wavHeader16k = $this->wavFromPcm($this->sinePcm(3));

        $this->post('/api/v1/ai/recitation/assess-audio', [
            'target_text'              => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
            'audio'                    => UploadedFile::fake()->createWithContent('r.wav', $wavHeader16k),
            'audio_context_sample_rate' => 16000,   // ← matches WAV header: no mismatch
        ])->assertOk();

        // WAV header must be unchanged.
        $this->assertSame(16000, $state->capturedSampleRate, 'Server must NOT rewrite WAV header when flutter_rate matches wav header');

        // No repaired file should be written.
        $this->assertFalse(
            Storage::disk('local')->exists('debug/last_recitation_repaired.wav'),
            'No repaired WAV should be written when there is no mismatch',
        );
    }

    // ── Existing STT evaluation test ──────────────────────────────────────────

    public function test_internal_stt_evaluation_returns_wer_missing_extra_confidence_and_timestamps(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->app->bind(SttProvider::class, fn (): SttProvider => new class implements SttProvider
        {
            public function transcribe(UploadedFile $audio): SttTranscription
            {
                return new SttTranscription(
                    transcript: 'قل الله احد الرحمن',
                    confidence: 0.88,
                    words: [
                        new SttWord('قل', 0.00, 0.20, 0.91),
                        new SttWord('الله', 0.25, 0.65, 0.89),
                        new SttWord('احد', 0.70, 1.00, 0.86),
                        new SttWord('الرحمن', 1.05, 1.50, 0.81),
                    ],
                    durationMs: 1600,
                );
            }
        });

        $this->post('/api/stt/evaluate', [
            'target_text' => 'قل هو الله أحد',
            'audio' => UploadedFile::fake()->create('recitation.pcm', 32, 'audio/pcm'),
        ])->assertOk()
            ->assertJsonPath('data.wer', 0.5)
            ->assertJsonPath('data.missing_words.0', 'هو')
            ->assertJsonPath('data.extra_words.0', 'الرحمن')
            ->assertJsonPath('data.confidence', 0.88)
            ->assertJsonPath('data.timestamps.0.word', 'قل')
            ->assertJsonPath('data.timestamps.0.start_ms', 0)
            ->assertJsonStructure(['stt_result_id']);
    }

    private function sinePcm(int $seconds): string
    {
        $sampleRate = 16000;
        $samples = $sampleRate * $seconds;
        $bytes = '';

        for ($i = 0; $i < $samples; $i++) {
            $value = (int) round(sin(2 * M_PI * 440 * ($i / $sampleRate)) * 12000);
            if ($value < 0) {
                $value += 65536;
            }
            $bytes .= pack('v', $value);
        }

        return $bytes;
    }

    private function wavFromPcm(string $pcm): string
    {
        $sampleRate = 16000;
        $channels = 1;
        $dataLength = strlen($pcm);

        return 'RIFF'
            .pack('V', 36 + $dataLength)
            .'WAVE'
            .'fmt '
            .pack('VvvVVvv', 16, 1, $channels, $sampleRate, $sampleRate * $channels * 2, $channels * 2, 16)
            .'data'
            .pack('V', $dataLength)
            .$pcm;
    }
}
