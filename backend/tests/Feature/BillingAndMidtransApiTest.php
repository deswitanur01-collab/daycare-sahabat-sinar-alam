<?php

namespace Tests\Feature;

use App\Models\Child;
use App\Models\Package;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BillingAndMidtransApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_activity_invoice_uses_age_based_tariff_for_each_package_type(): void
    {
        $this->seed(\Database\Seeders\PackageSeeder::class);

        $caregiver = User::create([
            'name' => 'Kepala Pengasuh',
            'email' => 'kepala2@example.com',
            'phone' => '085704682838',
            'password' => 'Password123!',
            'role' => 'head_caregiver',
        ]);
        $parent = User::create([
            'name' => 'Parent',
            'email' => 'parent2@example.com',
            'phone' => '081111111111',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        $expected = [
            ['daily', 3, 80000],
            ['daily', 30, 70000],
            ['weekly', 3, 300000],
            ['weekly', 30, 250000],
            ['monthly', 3, 800000],
            ['monthly', 30, 700000],
        ];

        Sanctum::actingAs($caregiver);

        foreach ($expected as [$duration, $ageMonths, $price]) {
            $base = Package::where('duration_type', $duration)->where('min_age_months', 0)->first();
            $child = Child::create([
                'parent_id' => $parent->id,
                'package_id' => $base->id,
                'full_name' => "Anak {$duration} {$ageMonths}",
                'gender' => 'L',
                'birth_date' => now()->subMonths($ageMonths)->toDateString(),
                'status' => 'active',
            ]);

            $this->postJson('/api/v1/invoices', [
                'child_id' => $child->id,
                'type' => 'activity',
                'billing_period' => '2026-12',
                'title' => "Tagihan {$duration}",
            ])->assertCreated()->assertJsonPath('data.amount', $price);
        }
    }

    public function test_invoice_creation_midtrans_snap_and_webhook_verification_flow(): void
    {
        Config::set('midtrans.server_key', 'SB-Mid-server-TESTKEY123');
        Config::set('midtrans.is_production', false);

        Http::fake([
            'https://app.sandbox.midtrans.com/snap/v1/transactions' => Http::response([
                'token' => 'snap-token-abc-123',
                'redirect_url' => 'https://app.sandbox.midtrans.com/snap/v2/vtweb/snap-token-abc-123',
            ], 201),
        ]);

        $package = Package::create([
            'name' => 'Paket Bulanan',
            'age_group' => '1 tahun ke atas',
            'min_age_months' => 12,
            'duration_type' => 'monthly',
            'price' => 700000,
        ]);

        Package::create([
            'name' => 'Paket Bulanan',
            'age_group' => 'Di bawah 1 tahun',
            'min_age_months' => 0,
            'max_age_months' => 11,
            'duration_type' => 'monthly',
            'price' => 800000,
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
            'package_id' => $package->id,
            'full_name' => 'Anak A',
            'gender' => 'L',
            'birth_date' => now()->subMonths(6)->toDateString(),
            'status' => 'active',
        ]);

        // 1. Caregiver creates invoice (anak 6 bulan -> tarif di bawah 1 tahun, Rp 800.000)
        Sanctum::actingAs($caregiver);
        $invResp = $this->postJson('/api/v1/invoices', [
            'child_id' => $childA->id,
            'type' => 'activity',
            'billing_period' => '2026-12',
            'title' => 'SPP Desember 2026',
        ]);

        $invResp->assertCreated()
            ->assertJsonPath('data.amount', 800000)
            ->assertJsonPath('data.type', 'activity')
            ->assertJsonPath('data.due_date', now()->toDateString())
            ->assertJsonPath('data.status', 'unpaid');

        // Biaya pendaftaran wajib menyertakan nominal
        $this->postJson('/api/v1/invoices', [
            'child_id' => $childA->id,
            'type' => 'registration',
            'billing_period' => '2026-12',
            'title' => 'Biaya Pendaftaran',
        ])->assertStatus(422);

        $this->postJson('/api/v1/invoices', [
            'child_id' => $childA->id,
            'type' => 'registration',
            'billing_period' => '2026-12',
            'title' => 'Biaya Pendaftaran',
            'amount' => 150000,
        ])->assertCreated()->assertJsonPath('data.type', 'registration');

        $invoiceId = $invResp->json('data.id');

        $this->assertDatabaseHas('notifications', [
            'user_id' => $parentA->id,
            'type' => 'invoice_created',
        ]);

        // 2. Parent B cannot view or pay Parent A's invoice (IDOR check)
        Sanctum::actingAs($parentB);
        $this->getJson("/api/v1/invoices/{$invoiceId}")->assertForbidden();
        $this->postJson("/api/v1/invoices/{$invoiceId}/pay")->assertForbidden();

        // 3. Parent A initiates Midtrans Snap payment
        Sanctum::actingAs($parentA);
        $payResp = $this->postJson("/api/v1/invoices/{$invoiceId}/pay");
        $payResp->assertCreated()
            ->assertJsonPath('data.snap_token', 'snap-token-abc-123')
            ->assertJsonPath('data.transaction_status', 'pending');

        $orderId = $payResp->json('data.order_id');
        $grossAmount = '800000.00';
        $statusCode = '200';

        // 4. Invalid signature webhook is rejected 403
        $this->postJson('/api/v1/payments/midtrans/webhook', [
            'order_id' => $orderId,
            'status_code' => $statusCode,
            'gross_amount' => $grossAmount,
            'transaction_status' => 'settlement',
            'signature_key' => 'invalid-signature',
        ])->assertForbidden();

        // 5. Valid SHA-512 signature webhook marks invoice paid & notifies both roles
        $validSig = hash('sha512', $orderId.$statusCode.$grossAmount.'SB-Mid-server-TESTKEY123');
        $this->postJson('/api/v1/payments/midtrans/webhook', [
            'order_id' => $orderId,
            'status_code' => $statusCode,
            'gross_amount' => $grossAmount,
            'transaction_status' => 'settlement',
            'payment_type' => 'qris',
            'transaction_id' => 'mid-tx-999',
            'signature_key' => $validSig,
        ])->assertOk()
            ->assertJsonPath('data.transaction_status', 'settlement');

        $this->assertDatabaseHas('invoices', [
            'id' => $invoiceId,
            'status' => 'paid',
        ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $parentA->id,
            'type' => 'payment_success',
        ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $caregiver->id,
            'type' => 'payment_received',
        ]);

        // 6. Paid invoice cannot be paid again or cancelled
        $this->postJson("/api/v1/invoices/{$invoiceId}/pay")->assertStatus(422);

        Sanctum::actingAs($caregiver);
        $this->patchJson("/api/v1/invoices/{$invoiceId}/cancel")->assertStatus(422);
        $this->postJson("/api/v1/invoices/{$invoiceId}/remind")->assertStatus(422);
    }

    public function test_caregiver_can_send_in_app_due_date_payment_reminders(): void
    {
        $this->seed(\Database\Seeders\PackageSeeder::class);

        $caregiver = User::create([
            'name' => 'Kepala Pengasuh',
            'email' => 'kepala3@example.com',
            'phone' => '085704682838',
            'password' => 'Password123!',
            'role' => 'head_caregiver',
        ]);

        $parent = User::create([
            'name' => 'Parent 3',
            'email' => 'parent3@example.com',
            'phone' => '083333333333',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        $pkg = Package::first();
        $child = Child::create([
            'parent_id' => $parent->id,
            'package_id' => $pkg->id,
            'full_name' => 'Anak Reminder',
            'gender' => 'P',
            'birth_date' => now()->subMonths(18)->toDateString(),
            'status' => 'active',
        ]);

        Sanctum::actingAs($caregiver);
        $inv = $this->postJson('/api/v1/invoices', [
            'child_id' => $child->id,
            'type' => 'activity',
            'billing_period' => '2026-12',
            'title' => 'Tagihan Jatuh Tempo',
            'due_date' => now()->subDay()->toDateString(),
        ])->assertCreated();

        $invoiceId = $inv->json('data.id');

        // Parent cannot trigger reminder endpoints
        Sanctum::actingAs($parent);
        $this->postJson("/api/v1/invoices/{$invoiceId}/remind")->assertForbidden();
        $this->postJson('/api/v1/invoices/send-reminders')->assertForbidden();

        // Caregiver sends batch reminders (1 sent)
        Sanctum::actingAs($caregiver);
        $this->postJson('/api/v1/invoices/send-reminders')
            ->assertOk()
            ->assertJsonPath('data.sent_count', 1);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $parent->id,
            'type' => 'invoice_due_reminder',
            'reference_id' => $invoiceId,
        ]);

        // Re-running batch on the same day does not duplicate reminder
        $this->postJson('/api/v1/invoices/send-reminders')
            ->assertOk()
            ->assertJsonPath('data.sent_count', 0);

        // Individual manual reminder works
        $this->postJson("/api/v1/invoices/{$invoiceId}/remind")
            ->assertOk()
            ->assertJsonPath('data.invoice_id', $invoiceId);
    }
}
