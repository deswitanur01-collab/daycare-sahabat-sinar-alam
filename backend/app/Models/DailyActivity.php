<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DailyActivity extends Model
{
    use HasFactory;

    protected $fillable = [
        'child_id',
        'activity_date',
        'activity_time',
        'category',
        'title',
        'description',
        'is_shared',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'activity_date' => 'date',
            'is_shared' => 'boolean',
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

    public function mediaFiles()
    {
        return $this->hasMany(MediaFile::class, 'activity_id');
    }
}
