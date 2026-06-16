<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('mission_surahs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('mission_id')->constrained('missions')->restrictOnDelete();
            $table->foreignUuid('surah_id')->constrained('surahs')->restrictOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->unsignedSmallInteger('sequence_order')->default(1);
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(['mission_id', 'surah_id', 'start_ayah', 'end_ayah'], 'mission_surahs_range_unique');
            $table->index(['mission_id', 'sequence_order']);
            $table->index(['surah_id', 'deleted_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('mission_surahs');
    }
};
