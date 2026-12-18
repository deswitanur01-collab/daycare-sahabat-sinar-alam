<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('development_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->enum('semester', ['ganjil', 'genap']);
            $table->string('academic_year', 20);
            $table->unsignedInteger('age_in_months')->nullable();
            $table->text('fine_motor_notes')->nullable();
            $table->text('gross_motor_notes')->nullable();
            $table->text('language_speech_notes')->nullable();
            $table->text('social_independence_notes')->nullable();
            $table->text('conclusion')->nullable();
            $table->text('recommendation')->nullable();
            $table->enum('status', ['draft', 'published'])->default('draft')->index();
            $table->timestamp('published_at')->nullable();
            $table->foreignId('created_by')->constrained('users')->restrictOnDelete();
            $table->timestamps();

            $table->index('child_id');
            $table->unique(['child_id', 'semester', 'academic_year']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('development_reports');
    }
};
