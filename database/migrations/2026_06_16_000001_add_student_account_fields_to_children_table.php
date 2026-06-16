<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('children', function (Blueprint $table) {
            $table->foreignUuid('account_user_id')->nullable()->after('user_id')
                ->constrained('users')->nullOnDelete();
            $table->string('account_type', 20)->default('junior')->after('account_user_id');
            $table->index('account_type');
        });

        Schema::table('children', function (Blueprint $table) {
            $table->uuid('user_id')->nullable()->change();
        });
    }

    public function down(): void
    {
        Schema::table('children', function (Blueprint $table) {
            $table->uuid('user_id')->nullable(false)->change();
        });

        Schema::table('children', function (Blueprint $table) {
            $table->dropIndex(['account_type']);
            $table->dropConstrainedForeignId('account_user_id');
            $table->dropColumn('account_type');
        });
    }
};
