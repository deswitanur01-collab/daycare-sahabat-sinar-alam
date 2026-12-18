<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('daily_activities', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->nullable()->constrained('children')->cascadeOnDelete();
            $table->date('activity_date')->index();
            $table->time('activity_time');
            $table->string('category', 60);
            $table->string('title', 150);
            $table->text('description')->nullable();
            $table->boolean('is_shared')->default(false);
            $table->foreignId('created_by')->constrained('users')->restrictOnDelete();
            $table->timestamps();

            $table->index('child_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('daily_activities');
    }
};
