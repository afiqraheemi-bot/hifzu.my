<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('validation_recitations', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('child_id')->nullable()->constrained('children')->nullOnDelete();

            // Recitation scope
            $table->string('surah_slug', 60)->nullable();
            $table->unsignedSmallInteger('start_ayah')->nullable();
            $table->unsignedSmallInteger('end_ayah')->nullable();

            // Pipeline inputs
            $table->text('target_text');
            $table->text('transcript');
            $table->string('audio_path', 500)->nullable();
            $table->unsignedInteger('audio_duration_ms')->nullable();

            // STT provenance
            $table->string('stt_provider', 50)->nullable();
            $table->decimal('stt_confidence', 5, 4)->nullable();
            $table->unsignedInteger('stt_latency_ms')->nullable();
            $table->json('word_timestamps_json')->nullable();
            $table->json('word_confidence_json')->nullable();

            // Engine output (full, for replay)
            $table->decimal('accuracy_score', 5, 2);
            $table->unsignedSmallInteger('critical_error_count')->default(0);
            $table->unsignedSmallInteger('warning_count')->default(0);
            $table->unsignedSmallInteger('tajwid_note_count')->default(0);
            $table->json('errors_json');
            $table->json('words_json');
            $table->json('ayahs_json')->nullable();
            $table->json('tajwid_notes_json')->nullable();

            // Diversity metadata (derived at collection time)
            $table->string('reciter_age_group', 20)->nullable(); // child, teen, adult
            $table->unsignedSmallInteger('reciter_age_months')->nullable();

            // User-reported issue (populated via flag endpoint)
            $table->string('user_reported_issue', 30)->nullable(); // wrong_score, missing_error, false_error, other
            $table->text('user_correction_text')->nullable();
            $table->timestampTz('user_reported_at')->nullable();

            // Review workflow
            $table->string('review_status', 20)->default('not_reviewed'); // not_reviewed, needs_review, reviewed, skipped
            $table->unsignedSmallInteger('review_count')->default(0);

            // Source (which endpoint produced this)
            $table->string('source', 20)->default('transcript'); // transcript, audio

            $table->timestampsTz();

            $table->index(['review_status', 'created_at']);
            $table->index(['user_id', 'created_at']);
            $table->index(['child_id', 'created_at']);
            $table->index(['accuracy_score', 'created_at']);
            $table->index(['user_reported_issue', 'created_at']);
            $table->index('source');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('validation_recitations');
    }
};
