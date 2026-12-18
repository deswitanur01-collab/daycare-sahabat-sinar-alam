<?php

namespace Tests\Feature;

use App\Models\ChildRegistration;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ChildRegistrationApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_full_registration_rejection_resubmission_and_approval_flow(): void
    {
        Storage::fake('local');

        $package = Package::create([
            'name' => 'Paket Bulanan',
            'age_group' => '3-5 Tahun',
            'duration_type' => 'monthly',
            'price' => 1000000,
            'is_active' => true,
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

        // 1. Parent A submits registration
        Sanctum::actingAs($parentA);
        $submit = $this->post('/api/v1/registrations', [
            'package_id' => $package->id,
            'child_name' => 'Muhammad Fathulloh',
            'nickname' => 'Fathul',
            'gender' => 'L',
            'birth_place' => 'Kediri',
            'birth_date' => '2022-11-10',
            'kk_document' => UploadedFile::fake()->create('kk.jpg', 100, 'image/jpeg'),
            'birth_certificate' => UploadedFile::fake()->create('akta.pdf', 100, 'application/pdf'),
        ], ['Accept' => 'application/json']);

        $submit->assertCreated()
            ->assertJsonPath('data.status', 'pending');

        $regId = $submit->json('data.id');
        $reg = ChildRegistration::findOrFail($regId);
        Storage::disk('local')->assertExists($reg->kk_document_path);
        Storage::disk('local')->assertExists($reg->birth_certificate_path);

        // Caregiver received notification
        $this->assertDatabaseHas('notifications', [
            'user_id' => $caregiver->id,
            'type' => 'registration_submitted',
        ]);

        // 2. Parent B cannot access Parent A's registration or documents (IDOR check)
        Sanctum::actingAs($parentB);
        $this->getJson("/api/v1/registrations/{$regId}")->assertForbidden();
        $this->getJson("/api/v1/registrations/{$regId}/documents/kk")->assertForbidden();

        // 3. Head Caregiver can download document & reject registration
        Sanctum::actingAs($caregiver);
        $this->get("/api/v1/registrations/{$regId}/documents/kk")->assertOk();

        // Reject without reason fails 422
        $this->patchJson("/api/v1/registrations/{$regId}/verify", [
            'status' => 'rejected',
        ])->assertStatus(422);

        $this->patchJson("/api/v1/registrations/{$regId}/verify", [
            'status' => 'rejected',
            'rejection_reason' => 'Foto KK kurang jelas.',
        ])->assertOk()
            ->assertJsonPath('data.status', 'rejected')
            ->assertJsonPath('data.rejection_reason', 'Foto KK kurang jelas.');

        // 4. Parent A fixes and resubmits
        Sanctum::actingAs($parentA);
        $this->post("/api/v1/registrations/{$regId}", [
            '_method' => 'PUT',
            'child_name' => 'Muhammad Fathulloh Al-Fatih',
            'kk_document' => UploadedFile::fake()->create('kk_clear.jpg', 100, 'image/jpeg'),
        ], ['Accept' => 'application/json'])
            ->assertOk()
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.child_name', 'Muhammad Fathulloh Al-Fatih');

        // 5. Head Caregiver approves -> Child created + Parent notified
        Sanctum::actingAs($caregiver);
        $this->patchJson("/api/v1/registrations/{$regId}/verify", [
            'status' => 'approved',
        ])->assertOk()
            ->assertJsonPath('data.status', 'approved');

        $this->assertDatabaseHas('children', [
            'registration_id' => $regId,
            'parent_id' => $parentA->id,
            'full_name' => 'Muhammad Fathulloh Al-Fatih',
            'status' => 'active',
        ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $parentA->id,
            'type' => 'registration_approved',
        ]);

        // Double verification is rejected
        $this->patchJson("/api/v1/registrations/{$regId}/verify", [
            'status' => 'approved',
        ])->assertStatus(422);
    }
}
