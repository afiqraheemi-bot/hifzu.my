<?php

namespace App\Modules\AI\Presentation\Http\Controllers;

use App\Modules\AI\Application\Actions\AssessRecitation;
use App\Modules\AI\Application\Actions\RecordValidationRecitation;
use App\Modules\AI\Application\Contracts\SttProvider;
use App\Modules\AI\Application\Data\SttTranscription;
use App\Modules\AI\Application\Exceptions\SttProviderUnavailableException;
use App\Modules\AI\Application\Services\QuranTextNormalizer;
use App\Modules\AI\Application\Services\SttEvaluationService;
use App\Modules\AI\Infrastructure\Models\SttTranscriptionResult;
use App\Modules\AI\Presentation\Http\Requests\AssessAudioRecitationRequest;
use App\Modules\AI\Presentation\Http\Requests\AssessRecitationRequest;
use App\Modules\AI\Presentation\Http\Requests\EvaluateSttRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class RecitationAssessmentController
{
    public function store(
        AssessRecitationRequest $request,
        AssessRecitation $action,
        RecordValidationRecitation $recorder,
    ): JsonResponse {
        $requestId = $this->requestId($request);

        try {
            $assessment = $action->execute(
                $request->string('target_text')->toString(),
                $request->string('transcript')->toString(),
                $request->input('target_ayahs'),
                $request->only([
                    'transcript_confidence',
                    'transcript_alternatives',
                    'word_confidence',
                    'word_timestamps',
                    'utterance_timestamps',
                    'raw_audio_duration_ms',
                ]),
            );

            $validationId = $this->recordValidation($recorder, $assessment, [
                'user_id'              => $request->user()?->id,
                'child_id'             => $request->input('child_id'),
                'target_text'          => $request->string('target_text')->toString(),
                'transcript'           => $request->string('transcript')->toString(),
                'source'               => 'transcript',
                'audio_duration_ms'    => $request->input('raw_audio_duration_ms'),
                'word_confidence_json' => $request->input('word_confidence'),
                'word_timestamps_json' => $request->input('word_timestamps'),
                'target_ayahs'         => $request->input('target_ayahs'),
            ]);

            $this->logEndpointReturn('ai.recitation.assess', $request, [
                'request_id' => $requestId,
                'response_status' => 200,
                'transcript_length' => strlen($request->string('transcript')->toString()),
                'assessment_errors' => $assessment['errors'] ?? [],
            ]);

            return response()->json([
                'data'          => $assessment,
                'validation_id' => $validationId,
            ]);
        } catch (\Throwable $e) {
            $this->logEndpointReturn('ai.recitation.assess', $request, [
                'request_id' => $requestId,
                'response_status' => 422,
                'transcript_length' => strlen($request->string('transcript')->toString()),
                'exception_class' => $e::class,
                'exception_message' => $e->getMessage(),
                'target_text_length' => strlen($request->string('target_text')->toString()),
            ]);

            return response()->json([
                'message' => 'Penilaian bacaan gagal. Sila cuba semula.',
                'error' => app()->hasDebugModeEnabled() ? $e->getMessage() : null,
            ], 422);
        }
    }

    public function storeAudio(
        AssessAudioRecitationRequest $request,
        SttProvider $stt,
        AssessRecitation $action,
        QuranTextNormalizer $normalizer,
        RecordValidationRecitation $recorder,
    ): JsonResponse {
        $requestId = $this->requestId($request);

        try {
            $audioDebug = $this->captureDebugAudio($request);
            $audioForStt = $this->forensicAuditAndRepair($request, $audioDebug, $requestId);
            $startedAt = microtime(true);
            $transcription = $stt->transcribe($audioForStt);
            $latencyMs = (int) round((microtime(true) - $startedAt) * 1000);
            $metadata = $transcription->toAssessmentMetadata();
            $result = $this->persistTranscriptionResult($request, $transcription, $latencyMs, $requestId, $stt::class);

            // If STT returned no speech, signal the client to fall back to browser STT
            // rather than forwarding a zero-score assessment (which looks like a wrong
            // recitation rather than a recording issue).
            if (trim($transcription->transcript) === '') {
                Log::warning('Deepgram returned empty transcript; signalling fallback', [
                    'request_id' => $requestId,
                    'active_provider' => $this->providerName(),
                    'audio_bytes' => $request->file('audio')?->getSize(),
                    'audio_duration_ms' => $transcription->durationMs,
                    'audio_mime' => $request->file('audio')?->getMimeType(),
                    'audio_client_mime' => $request->file('audio')?->getClientMimeType(),
                ]);

                return response()->json([
                    'message' => 'Tiada bacaan dikesan oleh sistem. Sila cuba semula.',
                    'fallback_available' => true,
                    'empty_transcript' => true,
                ], 503);
            }

            $assessment = $action->execute(
                $request->string('target_text')->toString(),
                $transcription->transcript,
                $request->input('target_ayahs'),
                $metadata,
            );

            $validationId = $this->recordValidation($recorder, $assessment, [
                'user_id'              => $request->user()?->id,
                'child_id'             => $request->input('child_id'),
                'target_text'          => $request->string('target_text')->toString(),
                'transcript'           => $transcription->transcript,
                'source'               => 'audio',
                'stt_provider'         => $this->providerName(),
                'stt_confidence'       => $transcription->confidence,
                'stt_latency_ms'       => $latencyMs,
                'audio_duration_ms'    => $transcription->durationMs,
                'word_timestamps_json' => $metadata['word_timestamps'] ?? null,
                'word_confidence_json' => $metadata['word_confidence'] ?? null,
                'debug_audio_path'     => $audioDebug['debug_audio_path'] ?? null,
                'target_ayahs'         => $request->input('target_ayahs'),
            ]);

            if (app()->hasDebugModeEnabled()) {
                Log::debug('Backend STT assessment payload', [
                    'request_id' => $requestId,
                    'active_provider' => $this->providerName(),
                    'provider_class' => $stt::class,
                    'target_text' => $request->string('target_text')->toString(),
                    'normalized_target' => $normalizer->normalizeForComparison($request->string('target_text')->toString()),
                    'raw_transcript' => $transcription->transcript,
                    'normalized_transcript' => $normalizer->normalizeForComparison($transcription->transcript),
                    'transcript' => $transcription->transcript,
                    'confidence' => $transcription->confidence,
                    'words_count' => count($transcription->words),
                    'average_confidence' => $this->averageConfidence($transcription),
                    'word_timestamps' => $metadata['word_timestamps'] ?? [],
                    'word_confidence' => $metadata['word_confidence'] ?? [],
                    'alternatives' => $metadata['transcript_alternatives'] ?? [],
                    'audio_duration_ms' => $transcription->durationMs,
                    'duration_ms' => $audioDebug['duration_ms'] ?? $audioDebug['duration_estimate_ms'] ?? $transcription->durationMs,
                    'sample_rate' => $audioDebug['sample_rate'] ?? null,
                    'channels' => $audioDebug['channels'] ?? null,
                    'bit_depth' => $audioDebug['bit_depth'] ?? $audioDebug['bits_per_sample'] ?? null,
                    'rms_volume' => $audioDebug['rms_volume'] ?? null,
                    'peak_volume' => $audioDebug['peak_volume'] ?? null,
                    'wav_header_valid' => $audioDebug['wav_header_valid'] ?? null,
                    'deepgram_transcript' => $transcription->transcript,
                    'deepgram_words_count' => count($transcription->words),
                    'deepgram_confidence' => $transcription->confidence,
                    'audio_debug' => $audioDebug,
                    'latency_ms' => $latencyMs,
                    'assessment_result' => [
                        'accuracy_score' => $assessment['accuracy_score'] ?? null,
                        'errors' => $assessment['errors'] ?? [],
                        'tajwid_notes' => $assessment['tajwid_notes'] ?? [],
                    ],
                ]);
            }

            $this->logEndpointReturn('ai.recitation.assess-audio', $request, [
                'request_id' => $requestId,
                'response_status' => 200,
                'provider_class' => $stt::class,
                'transcript_length' => strlen($transcription->transcript),
                'audio_bytes' => $request->file('audio')?->getSize(),
                'audio_mime' => $request->file('audio')?->getMimeType(),
                'audio_client_mime' => $request->file('audio')?->getClientMimeType(),
                'audio_extension' => $request->file('audio')?->getClientOriginalExtension(),
                'duration_ms' => $audioDebug['duration_ms'] ?? $audioDebug['duration_estimate_ms'] ?? null,
                'sample_rate' => $audioDebug['sample_rate'] ?? null,
                'channels' => $audioDebug['channels'] ?? null,
                'bit_depth' => $audioDebug['bit_depth'] ?? $audioDebug['bits_per_sample'] ?? null,
                'rms_volume' => $audioDebug['rms_volume'] ?? null,
                'peak_volume' => $audioDebug['peak_volume'] ?? null,
                'wav_header_valid' => $audioDebug['wav_header_valid'] ?? null,
                'deepgram_transcript' => $transcription->transcript,
                'deepgram_words_count' => count($transcription->words),
                'deepgram_confidence' => $transcription->confidence,
                'audio_debug' => $audioDebug,
                'assessment_errors' => $assessment['errors'] ?? [],
            ]);

            return response()->json([
                'data'          => $assessment,
                'stt'           => $transcription->toArray(),
                'stt_result_id' => $result?->id,
                'validation_id' => $validationId,
            ]);
        } catch (SttProviderUnavailableException $e) {
            $this->logEndpointReturn('ai.recitation.assess-audio', $request, [
                'request_id' => $requestId,
                'response_status' => 503,
                'provider_class' => $stt::class,
                'transcript_length' => 0,
                'audio_bytes' => $request->file('audio')?->getSize(),
                'audio_mime' => $request->file('audio')?->getMimeType(),
                'audio_client_mime' => $request->file('audio')?->getClientMimeType(),
                'audio_extension' => $request->file('audio')?->getClientOriginalExtension(),
                'exception_class' => $e::class,
                'exception_message' => $e->getMessage(),
            ]);

            return response()->json([
                'message' => 'Penyedia transkripsi belum diaktifkan.',
                'fallback_available' => true,
                'error' => app()->hasDebugModeEnabled() ? $e->getMessage() : null,
            ], 503);
        } catch (\Throwable $e) {
            $this->logEndpointReturn('ai.recitation.assess-audio', $request, [
                'request_id' => $requestId,
                'response_status' => 422,
                'provider_class' => $stt::class,
                'transcript_length' => 0,
                'audio_bytes' => $request->file('audio')?->getSize(),
                'audio_mime' => $request->file('audio')?->getMimeType(),
                'audio_client_mime' => $request->file('audio')?->getClientMimeType(),
                'audio_extension' => $request->file('audio')?->getClientOriginalExtension(),
                'exception_class' => $e::class,
                'exception_message' => $e->getMessage(),
                'target_text_length' => strlen($request->string('target_text')->toString()),
            ]);

            return response()->json([
                'message' => 'Semak bacaan audio gagal. Sila cuba semula.',
                'error' => app()->hasDebugModeEnabled() ? $e->getMessage() : null,
            ], 422);
        }
    }

    private function recordValidation(
        RecordValidationRecitation $recorder,
        array $assessment,
        array $context,
    ): ?string {
        try {
            $record = $recorder->execute($assessment, $context);

            return $record->id;
        } catch (\Throwable $e) {
            Log::warning('validation: failed to record recitation', [
                'error' => $e->getMessage(),
                'class' => $e::class,
            ]);

            return null;
        }
    }

    public function downloadLatestDebugAudio()
    {
        abort_unless($this->debugAudioEnabled(), 404);

        $metadataPath = Storage::disk('local')->path('debug-audio/latest.json');
        $metadata = is_file($metadataPath)
            ? json_decode(file_get_contents($metadataPath) ?: '[]', true)
            : [];
        $path = Storage::disk('local')->path($metadata['debug_audio_path'] ?? 'debug-audio/latest.pcm');
        abort_unless(is_file($path), 404);

        return response()->download($path, basename($path), [
            'Content-Type' => $metadata['content_type'] ?? $metadata['mime_type'] ?? 'application/octet-stream',
            'X-Audio-Encoding' => (string) ($metadata['encoding'] ?? 'unknown'),
            'X-Audio-Sample-Rate' => (string) ($metadata['sample_rate'] ?? 'unknown'),
            'X-Audio-Channels' => (string) ($metadata['channels'] ?? 'unknown'),
        ]);
    }

    public function evaluate(
        EvaluateSttRequest $request,
        SttProvider $stt,
        SttEvaluationService $evaluation,
        QuranTextNormalizer $normalizer,
    ): JsonResponse {
        try {
            $startedAt = microtime(true);
            $transcription = $stt->transcribe($request->file('audio'));
            $latencyMs = (int) round((microtime(true) - $startedAt) * 1000);

            $result = $this->persistTranscriptionResult($request, $transcription, $latencyMs, null, $stt::class);

            $data = $evaluation->evaluate(
                $request->string('target_text')->toString(),
                $transcription,
            );

            if (app()->hasDebugModeEnabled()) {
                Log::debug('STT evaluation', [
                    'active_provider' => $this->providerName(),
                    'target_text' => $request->string('target_text')->toString(),
                    'normalized_target' => $normalizer->normalizeForComparison($request->string('target_text')->toString()),
                    'raw_transcript' => $transcription->transcript,
                    'normalized_transcript' => $normalizer->normalizeForComparison($transcription->transcript),
                    'transcript' => $transcription->transcript,
                    'words_count' => count($transcription->words),
                    'average_confidence' => $this->averageConfidence($transcription),
                    'word_timestamps' => $data['timestamps'],
                    'confidence' => $data['confidence'],
                    'wer' => $data['wer'],
                    'latency_ms' => $latencyMs,
                ]);
            }

            return response()->json([
                'data' => $data,
                'stt_result_id' => $result?->id,
            ]);
        } catch (SttProviderUnavailableException $e) {
            return response()->json([
                'message' => 'Penyedia transkripsi belum diaktifkan.',
                'fallback_available' => true,
                'error' => app()->hasDebugModeEnabled() ? $e->getMessage() : null,
            ], 503);
        }
    }

    /**
     * Runs a forensic comparison between what the WAV header claims (sample rate)
     * and what Flutter's AudioContext actually recorded at.  If they differ, the
     * WAV header is rewritten in-memory before being sent to Deepgram.
     *
     * Returns either the original UploadedFile (no mismatch / not a WAV) or a
     * new UploadedFile backed by a temp file whose WAV header is corrected.
     *
     * Evidence saved to storage/app/debug/last_recitation.wav on every call.
     */
    private function forensicAuditAndRepair(
        \Illuminate\Http\Request $request,
        array $audioDebug,
        string $requestId,
    ): \Illuminate\Http\UploadedFile {
        $audio = $request->file('audio');

        $wavHeaderRate   = (int) ($audioDebug['sample_rate'] ?? 0);
        $wavChannels     = (int) ($audioDebug['channels'] ?? 1);
        $wavBitDepth     = (int) ($audioDebug['bits_per_sample'] ?? $audioDebug['bit_depth'] ?? 16);
        $wavDataBytes    = (int) ($audioDebug['wav_data_bytes'] ?? 0);
        $wavHeaderDurMs  = (int) ($audioDebug['duration_ms'] ?? 0);
        $audioFormat     = $audioDebug['audio_format'] ?? 'unknown';

        $flutterRate     = (int) ($request->input('audio_context_sample_rate') ?? 0);
        $flutterDurMs    = (int) ($request->input('flutter_recording_duration_ms') ?? 0);

        // PCM frame count from raw data bytes (2 bytes × channels per frame)
        $bytesPerFrame  = $wavChannels * 2;
        $pcmFrames      = $bytesPerFrame > 0 ? intdiv($wavDataBytes, $bytesPerFrame) : 0;

        // Duration if the data were actually at the Flutter-reported rate
        $durationAtFlutterRateMs = ($flutterRate > 0 && $pcmFrames > 0)
            ? (int) round($pcmFrames / $flutterRate * 1000)
            : null;

        $mismatch = $flutterRate > 0
            && $wavHeaderRate > 0
            && $wavHeaderRate !== $flutterRate;

        $forensic = [
            'request_id'                  => $requestId,
            'mime_type'                   => $audioDebug['client_mime_type'] ?? $audioDebug['mime_type'] ?? null,
            'file_size_bytes'             => $audioDebug['audio_size_bytes'] ?? $audio?->getSize(),
            'audio_format'                => $audioFormat,
            'wav_header_sample_rate'      => $wavHeaderRate,
            'wav_header_channels'         => $wavChannels,
            'wav_header_bit_depth'        => $wavBitDepth,
            'wav_data_bytes'              => $wavDataBytes,
            'pcm_frame_count'             => $pcmFrames,
            'duration_at_header_rate_ms'  => $wavHeaderDurMs,
            'flutter_context_sample_rate' => $flutterRate ?: null,
            'flutter_recording_duration_ms' => $flutterDurMs ?: null,
            'duration_at_flutter_rate_ms' => $durationAtFlutterRateMs,
            'sample_rate_mismatch'        => $mismatch,
            'mismatch_ratio'              => ($mismatch && $wavHeaderRate > 0)
                ? round($flutterRate / $wavHeaderRate, 4)
                : null,
        ];

        if ($mismatch) {
            Log::warning('FORENSIC: WAV header sample rate ≠ Flutter AudioContext rate — repairing header before STT', array_merge($forensic, [
                'fix' => 'rewriting WAV header sample_rate from '.$wavHeaderRate.' to '.$flutterRate,
                'wav_header_file' => 'mobile/lib/features/ai_recitation/application/recitation_audio_recorder.dart',
                'wav_builder_method' => '_wavFromPcm16()',
                'wav_sample_rate_offset' => '24 bytes into WAV header (uint32-LE)',
            ]));
        } else {
            Log::debug('FORENSIC: WAV header sample rate audit', $forensic);
        }

        // Always save the raw uploaded file for offline inspection
        $rawBytes = $audio !== null ? (file_get_contents($audio->getRealPath()) ?: '') : '';
        if ($rawBytes !== '') {
            Storage::disk('local')->put('debug/last_recitation.wav', $rawBytes);
        }

        if (!$mismatch || $rawBytes === '' || $audioFormat !== 'wav') {
            return $audio;
        }

        // Repair: overwrite sample_rate (offset 24) and byte_rate (offset 28) in WAV header.
        $byteRate    = $flutterRate * $wavChannels * intdiv($wavBitDepth, 8);
        $repairedBytes = $rawBytes;
        $repairedBytes = substr_replace($repairedBytes, pack('V', $flutterRate), 24, 4);
        $repairedBytes = substr_replace($repairedBytes, pack('V', $byteRate), 28, 4);

        Storage::disk('local')->put('debug/last_recitation_repaired.wav', $repairedBytes);

        $tempPath = tempnam(sys_get_temp_dir(), 'hifzu_repair_');
        file_put_contents($tempPath, $repairedBytes);

        return new \Illuminate\Http\UploadedFile(
            $tempPath,
            'recording.wav',
            'audio/wav',
            null,
            true,
        );
    }

    private function providerName(): string
    {
        $provider = config('stt.provider');

        return is_string($provider) && trim($provider) !== '' ? $provider : 'none';
    }

    private function requestId(Request $request): string
    {
        $id = $request->headers->get('X-Request-Id');

        return is_string($id) && trim($id) !== '' ? trim($id) : (string) Str::uuid();
    }

    private function logEndpointReturn(string $event, Request $request, array $context): void
    {
        Log::debug($event.' return', array_merge([
            'request_id' => $context['request_id'] ?? null,
            'provider' => $this->providerName(),
            'active_provider' => $this->providerName(),
            'provider_class' => $context['provider_class'] ?? null,
            'transcript_length' => $context['transcript_length'] ?? null,
            'audio_bytes' => $context['audio_bytes'] ?? null,
            'exception_class' => $context['exception_class'] ?? null,
            'exception_message' => $context['exception_message'] ?? null,
            'response_status' => $context['response_status'] ?? null,
            'content_type' => $request->headers->get('content-type'),
            'is_json' => $request->isJson(),
            'has_audio' => $request->hasFile('audio'),
            'assessment_errors' => $context['assessment_errors'] ?? [],
        ], $context));
    }

    private function captureDebugAudio(AssessAudioRecitationRequest $request): array
    {
        $audio = $request->file('audio');
        if ($audio === null) {
            return [];
        }

        $bytes = file_get_contents($audio->getRealPath()) ?: '';
        $metadata = $this->analyzeAudioBytes(
            $bytes,
            $audio->getClientOriginalExtension(),
            $audio->getClientMimeType(),
            $audio->getMimeType(),
        );

        if ($this->debugAudioEnabled()) {
            $debugAudioPath = $metadata['debug_audio_path'] ?? 'debug-audio/latest.bin';
            Storage::disk('local')->put($debugAudioPath, $bytes);
            if (isset($metadata['_pcm_payload']) && is_string($metadata['_pcm_payload'])) {
                Storage::disk('local')->put('debug-audio/latest.pcm', $metadata['_pcm_payload']);
            }
            Storage::disk('local')->put(
                'debug-audio/latest.json',
                json_encode(array_diff_key($metadata, ['_pcm_payload' => true]), JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES),
            );

            Log::debug('Uploaded recitation audio debug', array_diff_key($metadata, ['_pcm_payload' => true]));
        }

        return array_diff_key($metadata, ['_pcm_payload' => true]);
    }

    private function analyzeAudioBytes(
        string $bytes,
        ?string $extension,
        ?string $clientMime,
        ?string $detectedMime,
    ): array {
        $extension = strtolower($extension ?: '');
        $clientMime = strtolower($clientMime ?: '');
        $detectedMime = strtolower($detectedMime ?: '');
        $contentType = $clientMime !== '' ? $clientMime : ($detectedMime !== '' ? $detectedMime : 'application/octet-stream');

        $base = [
            'audio_size_bytes' => strlen($bytes),
            'mime_type' => $detectedMime,
            'client_mime_type' => $clientMime,
            'content_type' => $contentType,
            'file_extension' => $extension,
        ];

        if ($this->isWavBytes($bytes) || in_array($extension, ['wav', 'wave'], true) || str_contains($contentType, 'wav')) {
            $wav = $this->parseWav($bytes);
            $metadata = $this->analyzeLinear16Pcm(
                $wav['pcm'],
                sampleRate: $wav['sample_rate'],
                channels: $wav['channels'],
                clientMime: $clientMime,
                detectedMime: $detectedMime,
            );

            return array_merge($metadata, $base, [
                'audio_format' => 'wav',
                'content_type' => 'audio/wav',
                'debug_audio_path' => 'debug-audio/latest.wav',
                'wav_header_valid' => $wav['valid'],
                'wav_audio_format' => $wav['audio_format'],
                'wav_data_bytes' => strlen($wav['pcm']),
                '_pcm_payload' => $wav['pcm'],
            ]);
        }

        if ($extension === 'pcm' || $clientMime === 'audio/pcm' || $detectedMime === 'audio/pcm') {
            return array_merge($this->analyzeLinear16Pcm(
                $bytes,
                sampleRate: 16000,
                channels: 1,
                clientMime: $clientMime,
                detectedMime: $detectedMime,
            ), $base, [
                'audio_format' => 'pcm',
                'content_type' => 'audio/pcm',
                'debug_audio_path' => 'debug-audio/latest.pcm',
                '_pcm_payload' => $bytes,
            ]);
        }

        return array_merge($base, [
            'audio_format' => str_contains($contentType, 'webm') ? 'webm' : 'unknown',
            'duration_estimate_ms' => null,
            'sample_rate' => null,
            'channels' => null,
            'encoding' => null,
            'bits_per_sample' => null,
            'rms_volume' => null,
            'peak_volume' => null,
            'rms_dbfs' => null,
            'peak_dbfs' => null,
            'clipped_samples' => null,
            'appears_silent' => null,
            'valid_pcm_byte_alignment' => null,
            'debug_audio_path' => 'debug-audio/latest.'.($extension !== '' ? $extension : 'bin'),
            'expected_deepgram_query' => [],
        ]);
    }

    private function analyzeLinear16Pcm(
        string $bytes,
        int $sampleRate,
        int $channels,
        ?string $clientMime,
        ?string $detectedMime,
    ): array
    {
        $bytesPerSample = 2;
        $audioSize = strlen($bytes);
        $sampleCount = intdiv($audioSize, $bytesPerSample * max(1, $channels));
        $durationMs = $sampleCount > 0
            ? (int) round(($sampleCount / $sampleRate) * 1000)
            : 0;

        $sumSquares = 0.0;
        $peak = 0;
        $clippedSamples = 0;

        for ($offset = 0; $offset + 1 < $audioSize; $offset += 2) {
            $value = unpack('v', substr($bytes, $offset, 2))[1] ?? 0;
            $signed = $value >= 32768 ? $value - 65536 : $value;
            $abs = abs($signed);
            $peak = max($peak, $abs);
            $sumSquares += $signed * $signed;

            if ($abs >= 32760) {
                $clippedSamples++;
            }
        }

        $rms = $sampleCount > 0 ? sqrt($sumSquares / $sampleCount) : 0.0;

        return [
            'audio_size_bytes' => $audioSize,
            'duration_estimate_ms' => $durationMs,
            'duration_ms' => $durationMs,
            'mime_type' => $detectedMime,
            'client_mime_type' => $clientMime,
            'sample_rate' => $sampleRate,
            'channels' => $channels,
            'encoding' => 'linear16',
            'bits_per_sample' => 16,
            'bit_depth' => 16,
            'rms_volume' => round($rms / 32768, 6),
            'peak_volume' => round($peak / 32768, 6),
            'rms_dbfs' => $rms > 0 ? round(20 * log10($rms / 32768), 2) : null,
            'peak_dbfs' => $peak > 0 ? round(20 * log10($peak / 32768), 2) : null,
            'clipped_samples' => $clippedSamples,
            'appears_silent' => $sampleCount === 0 || $peak < 328,
            'valid_pcm_byte_alignment' => $audioSize % 2 === 0,
            'expected_deepgram_query' => [
                'encoding' => 'linear16',
                'sample_rate' => (string) $sampleRate,
                'channels' => (string) $channels,
            ],
        ];
    }

    private function isWavBytes(string $bytes): bool
    {
        return strlen($bytes) >= 12
            && substr($bytes, 0, 4) === 'RIFF'
            && substr($bytes, 8, 4) === 'WAVE';
    }

    private function parseWav(string $bytes): array
    {
        $offset = 12;
        $audioFormat = null;
        $channels = 1;
        $sampleRate = 16000;
        $bitsPerSample = 16;
        $pcm = '';

        while ($offset + 8 <= strlen($bytes)) {
            $chunkId = substr($bytes, $offset, 4);
            $chunkSize = $this->uint32le(substr($bytes, $offset + 4, 4));
            $chunkStart = $offset + 8;
            $chunk = substr($bytes, $chunkStart, $chunkSize);

            if ($chunkId === 'fmt ' && strlen($chunk) >= 16) {
                $audioFormat = $this->uint16le(substr($chunk, 0, 2));
                $channels = $this->uint16le(substr($chunk, 2, 2));
                $sampleRate = $this->uint32le(substr($chunk, 4, 4));
                $bitsPerSample = $this->uint16le(substr($chunk, 14, 2));
            }

            if ($chunkId === 'data') {
                $pcm = $chunk;
                break;
            }

            $offset = $chunkStart + $chunkSize + ($chunkSize % 2);
        }

        return [
            'valid' => $this->isWavBytes($bytes) && $audioFormat === 1 && $bitsPerSample === 16 && $pcm !== '',
            'audio_format' => $audioFormat,
            'channels' => max(1, $channels),
            'sample_rate' => max(1, $sampleRate),
            'bits_per_sample' => $bitsPerSample,
            'pcm' => $pcm,
        ];
    }

    private function uint16le(string $bytes): int
    {
        return unpack('v', str_pad($bytes, 2, "\0"))[1] ?? 0;
    }

    private function uint32le(string $bytes): int
    {
        return unpack('V', str_pad($bytes, 4, "\0"))[1] ?? 0;
    }

    private function debugAudioEnabled(): bool
    {
        return app()->hasDebugModeEnabled() || app()->environment(['local', 'testing']);
    }

    private function persistTranscriptionResult(
        Request $request,
        SttTranscription $transcription,
        int $latencyMs,
        ?string $requestId,
        ?string $providerClass,
    ): ?SttTranscriptionResult {
        try {
            return SttTranscriptionResult::create([
                'user_id' => $request->user()?->getAuthIdentifier(),
                'provider_name' => $this->providerName(),
                'transcript' => $transcription->transcript,
                'confidence' => $transcription->confidence,
                'words_json' => array_map(fn ($word): array => $word->toArray(), $transcription->words),
                'audio_duration_ms' => $transcription->durationMs,
                'latency_ms' => $latencyMs,
            ]);
        } catch (\Throwable $e) {
            Log::warning('STT transcription result persistence failed', [
                'request_id' => $requestId,
                'provider' => $this->providerName(),
                'active_provider' => $this->providerName(),
                'provider_class' => $providerClass,
                'transcript_length' => strlen($transcription->transcript),
                'words_count' => count($transcription->words),
                'audio_duration_ms' => $transcription->durationMs,
                'latency_ms' => $latencyMs,
                'exception_class' => $e::class,
                'exception_message' => $e->getMessage(),
            ]);

            return null;
        }
    }

    private function averageConfidence($transcription): ?float
    {
        $confidences = array_values(array_filter(
            array_map(fn ($word): ?float => $word->confidence, $transcription->words),
            fn (?float $confidence): bool => $confidence !== null,
        ));

        if ($confidences === []) {
            return $transcription->confidence;
        }

        return round(array_sum($confidences) / count($confidences), 4);
    }
}
