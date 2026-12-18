<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiFoundationTest extends TestCase
{
    use RefreshDatabase;

    public function test_health_endpoint_returns_consistent_json(): void
    {
        $response = $this->getJson('/api/v1/health');

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'version' => 'v1',
                ],
            ]);
    }

    public function test_unknown_api_endpoint_returns_404_json_envelope(): void
    {
        $response = $this->getJson('/api/v1/non-existent-endpoint');

        $response->assertNotFound()
            ->assertJson([
                'success' => false,
            ]);
    }

    public function test_role_middleware_enforces_rbac_and_active_user(): void
    {
        Route::middleware(['auth:sanctum', 'active', 'role:head_caregiver'])
            ->get('/api/v1/_test/caregiver-only', fn () => response()->json(['success' => true]));

        $parent = User::create([
            'name' => 'Parent Test',
            'email' => 'parent.test@example.com',
            'phone' => '081111111111',
            'password' => 'Password123!',
            'role' => 'parent',
            'is_active' => true,
        ]);

        Sanctum::actingAs($parent);
        $this->getJson('/api/v1/_test/caregiver-only')
            ->assertForbidden()
            ->assertJson(['success' => false]);

        $caregiver = User::create([
            'name' => 'Caregiver Test',
            'email' => 'caregiver.test@example.com',
            'phone' => '082222222222',
            'password' => 'Password123!',
            'role' => 'head_caregiver',
            'is_active' => true,
        ]);

        Sanctum::actingAs($caregiver);
        $this->getJson('/api/v1/_test/caregiver-only')
            ->assertOk()
            ->assertJson(['success' => true]);

        $caregiver->update(['is_active' => false]);
        $this->getJson('/api/v1/_test/caregiver-only')
            ->assertForbidden()
            ->assertJson(['success' => false]);
    }
}
