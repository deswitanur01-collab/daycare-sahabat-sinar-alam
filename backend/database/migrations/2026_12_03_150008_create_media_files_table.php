<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('media_files', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->nullable()->constrained('children')->cascadeOnDelete();
            $table->foreignId('activity_id')->nullable()->constrained('daily_activities')->nullOnDelete();
            $table->enum('media_type', ['image', 'video']);
            $table->string('file_path');
            $table->string('mime_type', 100);
            $table->unsignedBigInteger('file_size');
            $table->text('caption')->nullable();
            $table->date('captured_date')->index();
            $table->foreignId('uploaded_by')->constrained('users')->restrictOnDelete();
            $table->timestamps();

            $table->index('child_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('media_files');
    }
};
