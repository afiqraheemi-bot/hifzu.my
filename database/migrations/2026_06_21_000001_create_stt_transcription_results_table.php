<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stt_transcription_results', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('provider_name', 50);
            $table->text('transcript')->nullable();
            $table->decimal('confidence', 5, 4)->nullable();
            $table->json('words_json')->nullable();
            $table->unsignedInteger('audio_duration_ms')->nullable();
            $table->unsignedInteger('latency_ms')->nullable();
            $table->timestampsTz();

            $table->index(['provider_name', 'created_at']);
            $table->index(['user_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stt_transcription_results');
    }
};
