<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('child_conditions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->date('recorded_date')->index();
            $table->string('breakfast', 120)->nullable();
            $table->string('bowel_movement', 120)->nullable();
            $table->string('milk_intake', 120)->nullable();
            $table->string('mood', 50)->nullable();
            $table->decimal('temperature', 4, 1)->nullable();
            $table->string('health_status', 100);
            $table->text('private_notes')->nullable();
            $table->foreignId('recorded_by')->constrained('users')->restrictOnDelete();
            $table->timestamps();

            $table->index('child_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('child_conditions');
    }
};
