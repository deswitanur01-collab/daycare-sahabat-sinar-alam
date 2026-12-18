<?php

namespace Tests\Feature;

use App\Models\Attendance;
use App\Models\Child;
use App\Models\Invoice;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ReportNotificationDashboardApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_kpsp_report_notifications_and_role_based_dashboard(): void
    {
        $pkg = Package::create([
            'name' => 'Paket Bulanan Prasekolah',
            'age_group' => '3-5 Tahun',
            'duration_type' => 'monthly',
            'price' => 1000000,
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
            'full_name' => 'Muhammad Fathulloh',
            'gender' => 'L',
            'birth_date' => '2023-04-01',
            'status' => 'active',
        ]);

        // 1. Caregiver creates KPSP draft report
        Sanctum::actingAs($caregiver);
        $reportResp = $this->postJson('/api/v1/reports', [
            'child_id' => $childA->id,
            'semester' => 'ganjil',
            'academic_year' => '2026/2027',
            'age_in_months' => 44,
            'fine_motor_notes' => 'Mampu memegang pensil dengan presisi.',
            'gross_motor_notes' => 'Mampu berlari percaya diri dan melompat.',
            'language_speech_notes' => 'Mampu mengungkapkan keinginan dengan jelas.',
            'social_independence_notes' => 'Interaksi anak lebih aktif.',
            'conclusion' => 'Perkembangan anak sangat bagus, sesuai usia.',
            'recommendation' => 'Lakukan stimulasi sesuai usia anak.',
        ]);

        $reportResp->assertCreated()->assertJsonPath('data.status', 'draft');
        $reportId = $reportResp->json('data.id');

        // Duplicate semester report fails 422
        $this->postJson('/api/v1/reports', [
            'child_id' => $childA->id,
            'semester' => 'ganjil',
            'academic_year' => '2026/2027',
        ])->assertStatus(422);

        // Parent A cannot view draft report
        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/reports')->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/reports/{$reportId}")->assertForbidden();

        // 2. Caregiver publishes report -> Parent A notified
        Sanctum::actingAs($caregiver);
        $this->patchJson("/api/v1/reports/{$reportId}/publish")
            ->assertOk()
            ->assertJsonPath('data.status', 'published');

        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/reports')->assertOk()->assertJsonCount(1, 'data');
        $this->getJson("/api/v1/reports/{$reportId}")
            ->assertOk()
            ->assertJsonPath('data.age_in_months', 44);

        // Parent B still forbidden
        Sanctum::actingAs($parentB);
        $this->getJson("/api/v1/reports/{$reportId}")->assertForbidden();

        // 3. Notifications broadcast, read, read-all
        Sanctum::actingAs($caregiver);
        $this->postJson('/api/v1/notifications/broadcast', [
            'title' => 'Libur Nasional',
            'message' => 'Besok daycare libur nasional.',
        ])->assertCreated()->assertJsonPath('data.sent_count', 2);

        Sanctum::actingAs($parentA);
        $notifs = $this->getJson('/api/v1/notifications');
        $notifs->assertOk()->assertJsonPath('unread_count', 2);
        $firstNotifId = $notifs->json('data.0.id');

        // Parent B cannot mark Parent A's notification
        Sanctum::actingAs($parentB);
        $this->patchJson("/api/v1/notifications/{$firstNotifId}/read")->assertForbidden();

        Sanctum::actingAs($parentA);
        $this->patchJson("/api/v1/notifications/{$firstNotifId}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        $this->patchJson('/api/v1/notifications/read-all')->assertOk();
        $this->getJson('/api/v1/notifications')->assertOk()->assertJsonPath('unread_count', 0);

        // 4. Role-based Dashboard
        $today = now()->toDateString();
        Attendance::create([
            'child_id' => $childA->id,
            'attendance_date' => $today,
            'check_in_at' => "{$today} 08:00:00",
            'recorded_by' => $caregiver->id,
        ]);

        Invoice::create([
            'invoice_number' => 'INV-TEST-001',
            'child_id' => $childA->id,
            'parent_id' => $parentA->id,
            'package_id' => $pkg->id,
            'billing_period' => '2026-12',
            'title' => 'SPP Desember',
            'amount' => 1000000,
            'due_date' => '2026-12-10',
            'status' => 'unpaid',
            'created_by' => $caregiver->id,
        ]);

        Sanctum::actingAs($parentA);
        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.role', 'parent')
            ->assertJsonPath('data.children_count', 1)
            ->assertJsonPath('data.children.0.today_attendance_status', 'checked_in')
            ->assertJsonPath('data.unpaid_invoices_count', 1);

        Sanctum::actingAs($caregiver);
        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.role', 'head_caregiver')
            ->assertJsonPath('data.active_children_count', 1)
            ->assertJsonPath('data.today_present_count', 1)
            ->assertJsonPath('data.today_not_picked_up_count', 1)
            ->assertJsonPath('data.unpaid_invoices_count', 1);
    }
}
