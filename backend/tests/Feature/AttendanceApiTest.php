<?php

namespace Tests\Feature;

use App\Models\Child;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AttendanceApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_attendance_checkin_checkout_and_1700_late_pickup_rule(): void
    {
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

        $childB = Child::create([
            'parent_id' => $parentB->id,
            'package_id' => $pkg->id,
            'full_name' => 'Anak B',
            'gender' => 'P',
            'birth_date' => '2023-02-10',
            'status' => 'active',
        ]);

        // Parent cannot record check-in
        Sanctum::actingAs($parentA);
        $this->postJson('/api/v1/attendances/check-in', [
            'child_id' => $childA->id,
        ])->assertForbidden();

        // Caregiver records check-in for Anak A (on-time day) & Anak B (late day)
        Sanctum::actingAs($caregiver);
        $inA = $this->postJson('/api/v1/attendances/check-in', [
            'child_id' => $childA->id,
            'check_in_at' => '2026-12-03 08:00:00',
        ]);
        $inA->assertCreated();
        $attAId = $inA->json('data.id');

        // Duplicate check-in on same date fails 422
        $this->postJson('/api/v1/attendances/check-in', [
            'child_id' => $childA->id,
            'check_in_at' => '2026-12-03 09:00:00',
        ])->assertStatus(422);

        $inB = $this->postJson('/api/v1/attendances/check-in', [
            'child_id' => $childB->id,
            'check_in_at' => '2026-12-03 08:15:00',
        ]);
        $inB->assertCreated();
        $attBId = $inB->json('data.id');

        // Check-out earlier than check-in fails 422
        $this->postJson("/api/v1/attendances/{$attAId}/check-out", [
            'check_out_at' => '2026-12-03 07:30:00',
        ])->assertStatus(422);

        // On-time check-out (16:30)
        $this->postJson("/api/v1/attendances/{$attAId}/check-out", [
            'check_out_at' => '2026-12-03 16:30:00',
            'picked_up_by' => 'Ibu A',
        ])->assertOk()
            ->assertJsonPath('data.is_late_pickup', false)
            ->assertJsonPath('data.late_minutes', 0);

        // Late check-out (17:25 -> 25 minutes late)
        $this->postJson("/api/v1/attendances/{$attBId}/check-out", [
            'check_out_at' => '2026-12-03 17:25:00',
            'picked_up_by' => 'Ayah B',
        ])->assertOk()
            ->assertJsonPath('data.is_late_pickup', true)
            ->assertJsonPath('data.late_minutes', 25);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $parentB->id,
            'type' => 'attendance_late_pickup',
        ]);

        // Parent A only sees Anak A's attendance
        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/attendances')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.child_id', $childA->id);
    }
}
