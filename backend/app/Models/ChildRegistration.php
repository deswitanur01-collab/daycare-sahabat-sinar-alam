<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ChildRegistration extends Model
{
    use HasFactory;

    protected $fillable = [
        'parent_id',
        'package_id',
        'child_name',
        'nickname',
        'gender',
        'birth_place',
        'birth_date',
        'allergies',
        'special_notes',
        'kk_document_path',
        'birth_certificate_path',
        'status',
        'rejection_reason',
        'verified_by',
        'verified_at',
    ];

    protected function casts(): array
    {
        return [
            'birth_date' => 'date',
            'verified_at' => 'datetime',
        ];
    }

    public function parent()
    {
        return $this->belongsTo(User::class, 'parent_id');
    }

    public function package()
    {
        return $this->belongsTo(Package::class);
    }

    public function verifier()
    {
        return $this->belongsTo(User::class, 'verified_by');
    }

    public function child()
    {
        return $this->hasOne(Child::class, 'registration_id');
    }
}
