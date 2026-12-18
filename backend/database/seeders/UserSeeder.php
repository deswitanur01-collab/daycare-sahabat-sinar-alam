<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'pengasuh@sahabatsinaralam.id'],
            [
                'name' => 'Lulus Widya Wijayanti, S.Pd.',
                'phone' => '085704682838',
                'role' => 'head_caregiver',
                'is_active' => true,
            ]
        );

        $parent = User::updateOrCreate(
            ['email' => 'ortu@sahabatsinaralam.id'],
            [
                'name' => 'Bunda Fathulloh',
                'phone' => '081234567890',
                'password' => Hash::make('Password123!'),
                'role' => 'parent',
                'is_active' => true,
            ]
        );

        DB::table('parent_profiles')->updateOrInsert(
            ['user_id' => $parent->id],
            [
                'address' => 'Jl. Kawi III No. 20 Mojoroto, Kota Kediri',
                'occupation' => 'Pegawai Swasta',
                'emergency_contact_name' => 'Ayah Fathulloh',
                'emergency_contact_phone' => '081298765432',
                'created_at' => now(),
                'updated_at' => now(),
            ]
        );
    }
}
