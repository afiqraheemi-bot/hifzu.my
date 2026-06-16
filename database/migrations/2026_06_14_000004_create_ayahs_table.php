<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ayahs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('surah_id')->constrained('surahs')->restrictOnDelete();
            $table->unsignedSmallInteger('ayah_number');
            $table->unsignedSmallInteger('juz_number');
            $table->unsignedSmallInteger('page_number')->nullable();
            $table->text('text_uthmani');
            $table->text('text_translation')->nullable();
            $table->text('audio_url')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(['surah_id', 'ayah_number']);
            $table->index(['juz_number', 'ayah_number']);
            $table->index('page_number');
            $table->index('deleted_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ayahs');
    }
};
