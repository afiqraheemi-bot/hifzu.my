<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('validation_reviews', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('validation_recitation_id')->constrained('validation_recitations')->cascadeOnDelete();
            $table->foreignUuid('reviewer_id')->constrained('users')->restrictOnDelete();

            // What the engine said
            $table->string('engine_verdict', 20); // passed (>=80), failed (<80)

            // What the reviewer says the ground truth is
            $table->string('reviewer_verdict', 20); // correct, incorrect, uncertain

            // Disagreement classification (populated when engine and reviewer disagree)
            $table->string('disagreement_type', 30)->nullable();
            // Values: stt_error, tokenizer_error, alignment_error, scoring_error,
            //         ui_misunderstanding, user_actually_correct, no_disagreement

            // Optional: which specific word/error triggered the disagreement
            $table->unsignedSmallInteger('disputed_word_index')->nullable();
            $table->string('disputed_error_type', 40)->nullable();

            // Diversity tags added by reviewer (what couldn't be auto-derived)
            $table->json('session_tags')->nullable();
            // e.g. {"speed": "slow", "accent": "northern_malay", "gender": "female"}

            $table->text('reviewer_notes')->nullable();

            $table->timestampTz('reviewed_at');
            $table->timestampsTz();

            $table->index(['validation_recitation_id']);
            $table->index(['reviewer_id', 'reviewed_at']);
            $table->index(['disagreement_type', 'reviewed_at']);
            $table->index('reviewed_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('validation_reviews');
    }
};
