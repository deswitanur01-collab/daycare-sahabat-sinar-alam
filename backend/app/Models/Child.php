<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Child extends Model
{
    use HasFactory;

    protected $table = 'children';

    protected $fillable = [
        'parent_id',
        'registration_id',
        'package_id',
        'full_name',
        'nickname',
        'gender',
        'birth_place',
        'birth_date',
        'allergies',
        'special_notes',
        'photo_path',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'birth_date' => 'date',
        ];
    }

    public function parent()
    {
        return $this->belongsTo(User::class, 'parent_id');
    }

    public function registration()
    {
        return $this->belongsTo(ChildRegistration::class, 'registration_id');
    }

    public function package()
    {
        return $this->belongsTo(Package::class);
    }

    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }

    public function dailyActivities()
    {
        return $this->hasMany(DailyActivity::class);
    }

    public function conditions()
    {
        return $this->hasMany(ChildCondition::class);
    }

    public function mediaFiles()
    {
        return $this->hasMany(MediaFile::class);
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }

    public function developmentReports()
    {
        return $this->hasMany(DevelopmentReport::class);
    }
}
