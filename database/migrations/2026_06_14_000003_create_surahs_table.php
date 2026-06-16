<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('surahs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->unsignedSmallInteger('surah_number')->unique();
            $table->string('name_arabic');
            $table->string('name_transliteration');
            $table->string('name_translation')->nullable();
            $table->string('revelation_type', 20);
            $table->unsignedSmallInteger('ayah_count');
            $table->unsignedSmallInteger('juz_start')->nullable();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['revelation_type', 'deleted_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('surahs');
    }
};
