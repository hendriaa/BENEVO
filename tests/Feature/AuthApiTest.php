<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_donatur_can_login_with_email_case_insensitive_and_fetch_me(): void
    {
        $email = 'donatur_' . uniqid() . '@benevo.test';
        $donatur = User::create([
            'name'          => 'Donatur Uji',
            'email'         => $email,
            'phone'         => '0812' . random_int(10000000, 99999999),
            'password_hash' => Hash::make('Benevo123!'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $response = $this->postJson('/api/login', [
            'identifier'  => strtoupper($email),
            'password'    => 'Benevo123!',
            'device_name' => 'benevo_mobile',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('user.email', $email)
            ->assertJsonPath('user.role', 'donatur')
            ->assertJsonStructure(['token', 'user', 'data' => ['token', 'token_type', 'user']]);

        $token = $response->json('token');
        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/me')
            ->assertStatus(200)
            ->assertJsonPath('user.user_id', $donatur->user_id);
    }

    public function test_donatur_can_login_with_legacy_sha256_hash_and_auto_upgrades(): void
    {
        $email = 'legacy_' . uniqid() . '@benevo.test';
        $donatur = User::create([
            'name'          => 'Donatur Legacy',
            'email'         => $email,
            'password_hash' => hash('sha256', '12345678'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $response = $this->postJson('/api/login', [
            'identifier' => $email,
            'password'   => '12345678',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('user.user_id', $donatur->user_id);

        $donatur->refresh();
        $this->assertStringStartsWith('$2y$', (string) $donatur->password_hash);
    }

    public function test_donatur_login_fails_with_wrong_password_or_inactive_user(): void
    {
        $email = 'inactive_' . uniqid() . '@benevo.test';
        User::create([
            'name'          => 'Donatur Nonaktif',
            'email'         => $email,
            'password_hash' => Hash::make('Benevo123!'),
            'role'          => 'donatur',
            'is_active'     => false,
        ]);

        $this->postJson('/api/login', [
            'identifier' => $email,
            'password'   => 'salah',
        ])->assertStatus(401);

        $this->postJson('/api/login', [
            'identifier' => $email,
            'password'   => 'Benevo123!',
        ])->assertStatus(403);
    }
}
