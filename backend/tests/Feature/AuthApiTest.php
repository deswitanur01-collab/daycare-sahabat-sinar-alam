<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_parent_can_register_and_role_cannot_be_spoofed(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Ibu Siti',
            'email' => 'siti@example.com',
            'phone' => '081234567899',
            'password' => 'Password123!',
            'password_confirmation' => 'Password123!',
            'role' => 'head_caregiver',
            'address' => 'Jl. Kawi III No. 20',
        ]);

        $response->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.role', 'parent')
            ->assertJsonPath('data.user.parent_profile.address', 'Jl. Kawi III No. 20')
            ->assertJsonStructure([
                'data' => ['user', 'token', 'token_type'],
            ]);

        $this->assertDatabaseHas('users', [
            'email' => 'siti@example.com',
            'role' => 'parent',
        ]);
    }

    public function test_register_fails_with_duplicate_email(): void
    {
        User::create([
            'name' => 'Existing',
            'email' => 'dup@example.com',
            'phone' => '081234567890',
            'password' => 'Password123!',
            'role' => 'parent',
        ]);

        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'New User',
            'email' => 'dup@example.com',
            'phone' => '081234567891',
            'password' => 'Password123!',
            'password_confirmation' => 'Password123!',
        ]);

        $response->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonStructure(['errors' => ['email']]);
    }

    public function test_user_can_login_with_valid_credentials_and_cannot_with_invalid(): void
    {
        User::create([
            'name' => 'Kepala Pengasuh',
            'email' => 'kepala@example.com',
            'phone' => '085704682838',
            'password' => Hash::make('Password123!'),
            'role' => 'head_caregiver',
            'is_active' => true,
        ]);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'kepala@example.com',
            'password' => 'WrongPassword',
        ])->assertUnauthorized()->assertJsonPath('success', false);

        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'kepala@example.com',
            'password' => 'Password123!',
        ]);

        $login->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.role', 'head_caregiver');
    }

    public function test_inactive_user_cannot_login(): void
    {
        User::create([
            'name' => 'Inactive Parent',
            'email' => 'inactive@example.com',
            'phone' => '081234567890',
            'password' => Hash::make('Password123!'),
            'role' => 'parent',
            'is_active' => false,
        ]);

        $this->postJson('/api/v1/auth/login', [
            'email' => 'inactive@example.com',
            'password' => 'Password123!',
        ])->assertForbidden();
    }

    public function test_authenticated_user_can_view_update_profile_and_logout(): void
    {
        $register = $this->postJson('/api/v1/auth/register', [
            'name' => 'Bunda Ani',
            'email' => 'ani@example.com',
            'phone' => '081234567800',
            'password' => 'Password123!',
            'password_confirmation' => 'Password123!',
        ]);

        $token = $register->json('data.token');

        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'ani@example.com');

        // Wrong current password should fail 422
        $this->withToken($token)
            ->putJson('/api/v1/profile', [
                'current_password' => 'WrongPass!',
                'password' => 'NewPassword123!',
                'password_confirmation' => 'NewPassword123!',
            ])->assertStatus(422);

        // Valid profile + password update
        $this->withToken($token)
            ->putJson('/api/v1/profile', [
                'name' => 'Bunda Ani Updated',
                'address' => 'Mojoroto, Kediri',
                'current_password' => 'Password123!',
                'password' => 'NewPassword123!',
                'password_confirmation' => 'NewPassword123!',
            ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Bunda Ani Updated')
            ->assertJsonPath('data.parent_profile.address', 'Mojoroto, Kediri');

        // Logout revokes token
        $this->withToken($token)
            ->postJson('/api/v1/auth/logout')
            ->assertOk();

        $this->app['auth']->forgetGuards();

        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertUnauthorized();
    }
}
