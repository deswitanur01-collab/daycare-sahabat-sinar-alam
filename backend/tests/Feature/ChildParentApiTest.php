<?php

namespace Tests\Feature;

use App\Models\Child;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ChildParentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_isolation_and_caregiver_management_for_children_and_parents(): void
    {
        $pkg1 = Package::create([
            'name' => 'Paket 1',
            'age_group' => '1-3 Tahun',
            'duration_type' => 'monthly',
            'price' => 1000000,
        ]);

        $pkg2 = Package::create([
            'name' => 'Paket 2',
            'age_group' => '3-5 Tahun',
            'duration_type' => 'monthly',
            'price' => 1100000,
        ]);

        $caregiver = User::create([
            'name' => 'Kepala Pengasuh',
            'email' => 'kepala@example.com',
            'phone' => '085704682838',
            'password' => 'Password123!',
            'role' => 'head_caregiver',
        ]);

        $parentA = User::create([
            'name' => 'Parent A',
            'email' => 'parenta@example.com',
            'phone' => '081111111111',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        $parentB = User::create([
            'name' => 'Parent B',
            'email' => 'parentb@example.com',
            'phone' => '082222222222',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        $childA = Child::create([
            'parent_id' => $parentA->id,
            'package_id' => $pkg1->id,
            'full_name' => 'Anak A',
            'gender' => 'L',
            'birth_date' => '2023-01-10',
            'status' => 'active',
        ]);

        Child::create([
            'parent_id' => $parentB->id,
            'package_id' => $pkg1->id,
            'full_name' => 'Anak B',
            'gender' => 'P',
            'birth_date' => '2023-05-10',
            'status' => 'active',
        ]);

        // Parent A only sees Anak A, cannot access Anak B or /parents
        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/children')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.full_name', 'Anak A');

        $this->getJson('/api/v1/children/'.($childA->id + 1))->assertForbidden();
        $this->getJson('/api/v1/parents')->assertForbidden();

        // Parent A updates allergies, but package_id/status are ignored
        $this->putJson("/api/v1/children/{$childA->id}", [
            'allergies' => 'Kacang',
            'package_id' => $pkg2->id,
            'status' => 'inactive',
        ])->assertOk()
            ->assertJsonPath('data.allergies', 'Kacang')
            ->assertJsonPath('data.package_id', $pkg1->id)
            ->assertJsonPath('data.status', 'active');

        // Head Caregiver sees all children and parents
        Sanctum::actingAs($caregiver);
        $this->getJson('/api/v1/children')
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->putJson("/api/v1/children/{$childA->id}", [
            'package_id' => $pkg2->id,
        ])->assertOk()->assertJsonPath('data.package_id', $pkg2->id);

        $this->getJson('/api/v1/parents')
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->getJson("/api/v1/parents/{$parentA->id}")
            ->assertOk()
            ->assertJsonPath('data.parent.email', 'parenta@example.com')
            ->assertJsonCount(1, 'data.children');
    }
}
