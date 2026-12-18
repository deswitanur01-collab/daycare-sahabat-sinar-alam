<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DevelopmentReport extends Model
{
    use HasFactory;

    protected $fillable = [
        'child_id',
        'semester',
        'academic_year',
        'age_in_months',
        'fine_motor_notes',
        'gross_motor_notes',
        'language_speech_notes',
        'social_independence_notes',
        'conclusion',
        'recommendation',
        'status',
        'published_at',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'age_in_months' => 'integer',
            'published_at' => 'datetime',
        ];
    }

    public function child()
    {
        return $this->belongsTo(Child::class);
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
