<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('hafazan_attempts', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('hafazan_session_id')->constrained('hafazan_sessions')->restrictOnDelete();
            $table->foreignUuid('ayah_id')->constrained('ayahs')->restrictOnDelete();
            $table->unsignedSmallInteger('attempt_number')->default(1);
            $table->string('attempt_type', 30)->default('recall');
            $table->string('result', 30);
            $table->decimal('accuracy_score', 5, 2)->nullable();
            $table->unsignedSmallInteger('mistakes_count')->default(0);
            $table->unsignedSmallInteger('repetitions')->default(0);
            $table->unsignedInteger('duration_seconds')->default(0);
            $table->timestampTz('attempted_at')->useCurrent();
            $table->jsonb('metadata')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(
                ['hafazan_session_id', 'ayah_id', 'attempt_number'],
                'hafazan_attempts_session_ayah_number_unique',
            );
            $table->index(['hafazan_session_id', 'attempted_at']);
            $table->index(['ayah_id', 'result']);
            $table->index(['attempt_type', 'result']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('hafazan_attempts');
    }
};
