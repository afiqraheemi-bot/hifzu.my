<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('badges', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('child_id')->constrained('children')->restrictOnDelete();
            $table->string('badge_code', 100);
            $table->string('name', 150);
            $table->text('description')->nullable();
            $table->text('icon_url')->nullable();
            $table->string('category', 50)->nullable();
            $table->unsignedInteger('required_value')->nullable();
            $table->timestampTz('earned_at')->useCurrent();
            $table->foreignUuid('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('updated_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignUuid('deleted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->unique(['child_id', 'badge_code']);
            $table->index(['child_id', 'earned_at']);
            $table->index(['category', 'earned_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('badges');
    }
};
