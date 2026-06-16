<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('hafazan_sessions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('child_id')->constrained('children')->restrictOnDelete();
            $table->foreignUuid('mission_id')->nullable()->constrained('missions')->nullOnDelete();
            $table->foreignUuid('surah_id')->constrained('surahs')->restrictOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('status', 30)->default('in_progress');
            $table->unsignedInteger('duration_seconds')->default(0);
            $table->unsignedInteger('repetitions')->default(0);
            $table->decimal('accuracy_score', 5, 2)->nullable();
            $table->unsignedInteger('mistakes_count')->default(0);
            $table->unsignedInteger('xp_earned')->default(0);
            $table->timestampTz('started_at')->nullable();
            $table->timestampTz('completed_at')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['child_id', 'status', 'started_at']);
            $table->index(['mission_id', 'status']);
            $table->index(['surah_id', 'started_at']);
            $table->index(['child_id', 'completed_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('hafazan_sessions');
    }
};
