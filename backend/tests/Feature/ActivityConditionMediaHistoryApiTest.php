<?php

namespace Tests\Feature;

use App\Models\Attendance;
use App\Models\Child;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ActivityConditionMediaHistoryApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_activities_conditions_media_and_history_with_parent_isolation(): void
    {
        Storage::fake('local');

        $pkg = Package::create([
            'name' => 'Paket Harian',
            'age_group' => '1-3 Tahun',
            'duration_type' => 'daily',
            'price' => 75000,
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
            'package_id' => $pkg->id,
            'full_name' => 'Anak A',
            'gender' => 'L',
            'birth_date' => '2023-01-10',
            'status' => 'active',
        ]);

        Child::create([
            'parent_id' => $parentB->id,
            'package_id' => $pkg->id,
            'full_name' => 'Anak B',
            'gender' => 'P',
            'birth_date' => '2023-02-10',
            'status' => 'active',
        ]);

        $today = now()->toDateString();

        // Parent cannot create activity or condition
        Sanctum::actingAs($parentA);
        $this->postJson('/api/v1/activities', [])->assertForbidden();
        $this->postJson('/api/v1/conditions', [])->assertForbidden();

        // Caregiver creates individual + shared activity, condition, attendance, and media
        Sanctum::actingAs($caregiver);

        $this->postJson('/api/v1/activities', [
            'child_id' => $childA->id,
            'activity_date' => $today,
            'activity_time' => '09:00',
            'category' => 'Belajar',
            'title' => 'Latihan Meronce Khusus A',
            'is_shared' => false,
        ])->assertCreated();

        $sharedAct = $this->postJson('/api/v1/activities', [
            'activity_date' => $today,
            'activity_time' => '10:00',
            'category' => 'Bermain',
            'title' => 'Senam Pagi Bersama',
            'is_shared' => true,
        ]);
        $sharedAct->assertCreated();
        $sharedActId = $sharedAct->json('data.id');

        $this->postJson('/api/v1/conditions', [
            'child_id' => $childA->id,
            'recorded_date' => $today,
            'breakfast' => 'Habis 1 porsi',
            'bowel_movement' => 'Normal 1x',
            'milk_intake' => '200ml habis',
            'health_status' => 'Sehat',
            'private_notes' => 'Catatan khusus pribadi Anak A',
        ])->assertCreated();

        Attendance::create([
            'child_id' => $childA->id,
            'attendance_date' => $today,
            'check_in_at' => "{$today} 08:00:00",
            'recorded_by' => $caregiver->id,
        ]);

        $mediaA = $this->post('/api/v1/media', [
            'child_id' => $childA->id,
            'file' => UploadedFile::fake()->create('foto_a.jpg', 120, 'image/jpeg'),
            'caption' => 'Foto Anak A',
            'captured_date' => $today,
        ], ['Accept' => 'application/json']);
        $mediaA->assertCreated();
        $mediaAId = $mediaA->json('data.id');

        $mediaShared = $this->post('/api/v1/media', [
            'activity_id' => $sharedActId,
            'file' => UploadedFile::fake()->create('senam.mp4', 500, 'video/mp4'),
            'caption' => 'Video Senam Bersama',
            'captured_date' => $today,
        ], ['Accept' => 'application/json']);
        $mediaShared->assertCreated()->assertJsonPath('data.media_type', 'video');
        $mediaSharedId = $mediaShared->json('data.id');

        // Parent A sees both activities, condition, both media, and history
        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/activities')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/conditions')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.breakfast', 'Habis 1 porsi');
        $this->getJson('/api/v1/media')->assertOk()->assertJsonCount(2, 'data');
        $this->get("/api/v1/media/{$mediaAId}/stream")->assertOk();

        $this->getJson("/api/v1/children/{$childA->id}/history?period=daily")
            ->assertOk()
            ->assertJsonCount(1, 'data.attendances')
            ->assertJsonCount(2, 'data.activities')
            ->assertJsonCount(1, 'data.conditions')
            ->assertJsonCount(2, 'data.media');

        // Parent B only sees shared activity & shared media, CANNOT see Child A's condition, private media, or history
        Sanctum::actingAs($parentB);
        $this->getJson('/api/v1/activities')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Senam Pagi Bersama');
        $this->getJson('/api/v1/conditions')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/media')->assertOk()->assertJsonCount(1, 'data');
        $this->get("/api/v1/media/{$mediaSharedId}/stream")->assertOk();
        $this->get("/api/v1/media/{$mediaAId}/stream")->assertForbidden();
        $this->getJson("/api/v1/children/{$childA->id}/history")->assertForbidden();
    }
}
