<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('memorization_bank', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('child_id')->constrained('children')->restrictOnDelete();
            $table->foreignUuid('ayah_id')->constrained('ayahs')->restrictOnDelete();
            $table->foreignUuid('latest_hafazan_session_id')
                ->nullable()
                ->constrained('hafazan_sessions')
                ->nullOnDelete();
            $table->string('memorization_status', 30)->default('learning');
            $table->decimal('retention_score', 5, 2)->nullable();
            $table->unsignedInteger('successful_recalls')->default(0);
            $table->unsignedInteger('failed_recalls')->default(0);
            $table->unsignedInteger('repetition_count')->default(0);
            $table->decimal('ease_factor', 5, 2)->default(2.50);
            $table->timestampTz('memorized_at')->nullable();
            $table->timestampTz('last_reviewed_at')->nullable();
            $table->timestampTz('next_revision_at')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(['child_id', 'ayah_id']);
            $table->index(['child_id', 'next_revision_at']);
            $table->index(['child_id', 'memorization_status', 'deleted_at'], 'memorization_bank_status_index');
            $table->index(['ayah_id', 'memorization_status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('memorization_bank');
    }
};
