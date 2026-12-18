<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ChildCondition extends Model
{
    use HasFactory;

    protected $fillable = [
        'child_id',
        'recorded_date',
        'breakfast',
        'bowel_movement',
        'milk_intake',
        'health_status',
        'private_notes',
        'recorded_by',
    ];

    protected function casts(): array
    {
        return [
            'recorded_date' => 'date',
        ];
    }

    public function child()
    {
        return $this->belongsTo(Child::class);
    }

    public function recorder()
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }
}
