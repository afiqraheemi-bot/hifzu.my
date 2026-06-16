<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('mastery_scores', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('child_id')->constrained('children')->restrictOnDelete();
            $table->foreignUuid('surah_id')->constrained('surahs')->restrictOnDelete();
            $table->decimal('memorization_score', 5, 2)->default(0);
            $table->decimal('retention_score', 5, 2)->default(0);
            $table->decimal('murajaah_score', 5, 2)->default(0);
            $table->decimal('overall_score', 5, 2)->default(0);
            $table->string('mastery_level', 30)->default('not_started');
            $table->unsignedInteger('ayahs_memorized')->default(0);
            $table->unsignedInteger('ayahs_mastered')->default(0);
            $table->timestampTz('last_assessed_at')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(['child_id', 'surah_id']);
            $table->index(['child_id', 'mastery_level']);
            $table->index(['child_id', 'overall_score']);
            $table->index('last_assessed_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('mastery_scores');
    }
};
