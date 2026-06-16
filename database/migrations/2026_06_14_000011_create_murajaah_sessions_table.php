<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('murajaah_sessions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('child_id')->constrained('children')->restrictOnDelete();
            $table->foreignUuid('surah_id')->constrained('surahs')->restrictOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('status', 30)->default('scheduled');
            $table->string('murajaah_type', 30)->default('scheduled');
            $table->unsignedInteger('duration_seconds')->default(0);
            $table->decimal('accuracy_score', 5, 2)->nullable();
            $table->unsignedInteger('mistakes_count')->default(0);
            $table->unsignedInteger('xp_earned')->default(0);
            $table->timestampTz('scheduled_at')->nullable();
            $table->timestampTz('started_at')->nullable();
            $table->timestampTz('completed_at')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['child_id', 'status', 'scheduled_at']);
            $table->index(['child_id', 'completed_at']);
            $table->index(['surah_id', 'status']);
            $table->index(['murajaah_type', 'status']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('murajaah_sessions');
    }
};
