<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    /**
     * Register a new parent account along with its parent profile.
     *
     * @return array{user: User, token: string}
     */
    public function registerParent(array $data): array
    {
        return DB::transaction(function () use ($data) {
            $user = User::create([
                'name' => $data['name'],
                'email' => $data['email'],
                'phone' => $data['phone'],
                'password' => $data['password'],
                'role' => 'parent',
                'is_active' => true,
            ]);

            $user->parentProfile()->create(
                Arr::only($data, [
                    'nik',
                    'address',
                    'occupation',
                    'emergency_contact_name',
                    'emergency_contact_phone',
                ])
            );

            $user->load('parentProfile');
            $token = $user->createToken($data['device_name'] ?? 'android-app')->plainTextToken;

            return [
                'user' => $user,
                'token' => $token,
            ];
        });
    }

    /**
     * Authenticate a user and issue a Sanctum token.
     *
     * @return array{user: User, token: string}
     *
     * @throws AuthenticationException
     */
    public function login(array $credentials): array
    {
        $user = User::where('email', $credentials['email'])->first();

        if (! $user || ! Hash::check($credentials['password'], $user->password)) {
            throw new AuthenticationException('Email atau kata sandi salah.');
        }

        if (! $user->is_active) {
            abort(403, 'Akun Anda sedang dinonaktifkan. Silakan hubungi Kepala Pengasuh.');
        }

        if ($user->isParent()) {
            $user->load('parentProfile');
        }

        $token = $user->createToken($credentials['device_name'] ?? 'android-app')->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    /**
     * Revoke the current access token.
     */
    public function logout(User $user): void
    {
        $user->currentAccessToken()?->delete();
    }

    /**
     * Update the authenticated user's profile and optional parent profile.
     *
     * @throws ValidationException
     */
    public function updateProfile(User $user, array $data): User
    {
        return DB::transaction(function () use ($user, $data) {
            if (! empty($data['password'])) {
                if (! Hash::check($data['current_password'] ?? '', $user->password)) {
                    throw ValidationException::withMessages([
                        'current_password' => ['Kata sandi saat ini tidak sesuai.'],
                    ]);
                }
            }

            $userFields = Arr::only($data, ['name', 'phone']);
            if (! empty($data['password'])) {
                $userFields['password'] = $data['password'];
            }

            if ($userFields !== []) {
                $user->update($userFields);
            }

            if ($user->isParent()) {
                $profileFields = Arr::only($data, [
                    'nik',
                    'address',
                    'occupation',
                    'emergency_contact_name',
                    'emergency_contact_phone',
                ]);

                if ($profileFields !== []) {
                    $user->parentProfile()->updateOrCreate(
                        ['user_id' => $user->id],
                        $profileFields
                    );
                }

                $user->load('parentProfile');
            }

            return $user->fresh($user->isParent() ? ['parentProfile'] : []);
        });
    }
}
