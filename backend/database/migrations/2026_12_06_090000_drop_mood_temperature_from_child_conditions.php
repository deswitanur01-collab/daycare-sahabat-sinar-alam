<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('child_conditions', function (Blueprint $table) {
            $table->dropColumn(['mood', 'temperature']);
        });
    }

    public function down(): void
    {
        Schema::table('child_conditions', function (Blueprint $table) {
            $table->string('mood', 50)->nullable()->after('milk_intake');
            $table->decimal('temperature', 4, 1)->nullable()->after('mood');
        });
    }
};
