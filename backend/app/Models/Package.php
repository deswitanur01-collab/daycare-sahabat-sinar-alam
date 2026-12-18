<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Package extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'age_group',
        'min_age_months',
        'max_age_months',
        'description',
        'duration_type',
        'price',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'price' => 'decimal:2',
            'is_active' => 'boolean',
        ];
    }

    public function registrations()
    {
        return $this->hasMany(ChildRegistration::class);
    }

    public function children()
    {
        return $this->hasMany(Child::class);
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }
}
