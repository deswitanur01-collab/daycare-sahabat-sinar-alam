<?php

namespace Database\Seeders;

use App\Models\Package;
use Illuminate\Database\Seeder;

class PackageSeeder extends Seeder
{
    public function run(): void
    {
        $under = ['label' => 'Di bawah 1 tahun', 'min' => 0, 'max' => 11];
        $over = ['label' => '1 tahun ke atas', 'min' => 12, 'max' => null];

        $tiers = [
            ['name' => 'Paket Harian', 'duration' => 'daily', 'desc' => 'Penitipan harian, dibayar pada hari anak masuk.', 'under' => 80000, 'over' => 70000],
            ['name' => 'Paket Mingguan', 'duration' => 'weekly', 'desc' => 'Penitipan mingguan, dibayar pada hari pertama anak masuk.', 'under' => 300000, 'over' => 250000],
            ['name' => 'Paket Bulanan', 'duration' => 'monthly', 'desc' => 'Penitipan bulanan, dibayar pada hari pertama anak masuk.', 'under' => 800000, 'over' => 700000],
        ];

        // Hapus paket contoh lama bila belum dipakai data apa pun.
        Package::whereIn('name', [
            'Paket Harian Balita',
            'Paket Mingguan Balita',
            'Paket Bulanan Toddler',
            'Paket Bulanan Prasekolah',
        ])->get()->each(function (Package $old) {
            if (! $old->registrations()->exists() && ! $old->children()->exists() && ! $old->invoices()->exists()) {
                $old->delete();
            }
        });

        foreach ($tiers as $tier) {
            foreach ([['t' => $under, 'price' => $tier['under']], ['t' => $over, 'price' => $tier['over']]] as $row) {
                Package::updateOrCreate(
                    ['name' => $tier['name'], 'age_group' => $row['t']['label']],
                    [
                        'min_age_months' => $row['t']['min'],
                        'max_age_months' => $row['t']['max'],
                        'description' => $tier['desc'],
                        'duration_type' => $tier['duration'],
                        'price' => $row['price'],
                        'is_active' => true,
                    ]
                );
            }
        }
    }
}
