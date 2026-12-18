<?php

namespace Tests\Feature;

use App\Models\ChildRegistration;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PackageApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_users_can_list_packages_and_only_caregiver_can_manage(): void
    {
        $package = Package::create([
            'name' => 'Paket Harian',
            'age_group' => '1-3 Tahun',
            'duration_type' => 'daily',
            'price' => 75000,
            'is_active' => true,
        ]);

        $parent = User::create([
            'name' => 'Parent',
            'email' => 'parent@example.com',
            'phone' => '081234567890',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        Sanctum::actingAs($parent);

        $this->getJson('/api/v1/packages')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->postJson('/api/v1/packages', [
            'name' => 'Paket Illegal',
            'age_group' => '1-2 Tahun',
            'duration_type' => 'monthly',
            'price' => 1000000,
        ])->assertForbidden();

        $caregiver = User::create([
            'name' => 'Caregiver',
            'email' => 'caregiver@example.com',
            'phone' => '085704682838',
            'password' => 'Password123!',
            'role' => 'head_caregiver',
        ]);

        Sanctum::actingAs($caregiver);

        $created = $this->postJson('/api/v1/packages', [
            'name' => 'Paket Bulanan',
            'age_group' => '3-5 Tahun',
            'duration_type' => 'monthly',
            'price' => 1000000,
        ]);

        $created->assertCreated()->assertJsonPath('data.name', 'Paket Bulanan');
        $newId = $created->json('data.id');

        $this->putJson("/api/v1/packages/{$newId}", [
            'price' => 1050000,
        ])->assertOk()->assertJsonPath('data.price', 1050000);

        // Package in use cannot be deleted
        ChildRegistration::create([
            'parent_id' => $parent->id,
            'package_id' => $package->id,
            'child_name' => 'Ananda',
            'gender' => 'L',
            'birth_date' => '2023-01-01',
            'kk_document_path' => 'private/test/kk.pdf',
            'birth_certificate_path' => 'private/test/akta.pdf',
        ]);

        $this->deleteJson("/api/v1/packages/{$package->id}")->assertStatus(422);
        $this->deleteJson("/api/v1/packages/{$newId}")->assertOk();
    }
}
