<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_user_can_login_with_email_and_logout(): void
    {
        $user = User::create([
            'name'          => 'Test Donatur',
            'email'         => 'testdonatur_' . uniqid() . '@benevo.org',
            'phone'         => '081299990001',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $loginResponse = $this->postJson('/api/login', [
            'identifier' => $user->email,
            'password'   => 'password123',
        ]);

        $loginResponse->assertStatus(200)
            ->assertJsonPath('data.user.email', $user->email)
            ->assertJsonPath('data.user.role', 'donatur');

        $token = $loginResponse->json('data.token');
        $this->assertNotEmpty($token);

        $meResponse = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/me');

        $meResponse->assertStatus(200)
            ->assertJsonPath('data.user_id', $user->user_id);

        $logoutResponse = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/logout');

        $logoutResponse->assertStatus(200)
            ->assertJsonPath('message', 'Logout berhasil.');
    }

    public function test_user_can_login_with_phone_and_inactive_is_blocked(): void
    {
        $inactive = User::create([
            'name'          => 'Inactive Operator',
            'email'         => 'inactive_' . uniqid() . '@benevo.org',
            'phone'         => '081299990002',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => false,
        ]);

        $response = $this->postJson('/api/login', [
            'identifier' => $inactive->phone,
            'password'   => 'password123',
        ]);

        $response->assertStatus(403)
            ->assertJsonPath('message', 'Akun Anda tidak aktif.');
    }

    public function test_login_fails_with_wrong_password(): void
    {
        $user = User::create([
            'name'          => 'Test Admin',
            'email'         => 'testadmin_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('secret123'),
            'role'          => 'admin',
            'is_active'     => true,
        ]);

        $response = $this->postJson('/api/login', [
            'email'    => $user->email,
            'password' => 'wrong-password',
        ]);

        $response->assertStatus(401);
    }

    public function test_donatur_can_register_and_update_profile(): void
    {
        $email = 'donatur_reg_' . uniqid() . '@benevo.org';

        $registerResponse = $this->postJson('/api/register', [
            'name'                  => 'Donatur Baru',
            'email'                 => $email,
            'phone'                 => '081233334444',
            'password'              => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $registerResponse->assertStatus(201)
            ->assertJsonPath('data.user.name', 'Donatur Baru')
            ->assertJsonPath('data.user.email', $email)
            ->assertJsonPath('data.user.role', 'donatur');

        $token = $registerResponse->json('data.token');
        $this->assertNotEmpty($token);

        $updateResponse = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->putJson('/api/profile', [
                'name'  => 'Donatur Update',
                'email' => $email,
                'phone' => '081255556666',
            ]);

        $updateResponse->assertStatus(200)
            ->assertJsonPath('data.name', 'Donatur Update')
            ->assertJsonPath('data.phone', '081255556666');
    }

    public function test_user_can_request_verify_otp_and_reset_password(): void
    {
        $email = 'reset_' . uniqid() . '@benevo.org';
        User::create([
            'name'          => 'User Reset',
            'email'         => $email,
            'password_hash' => Hash::make('oldpass123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $forgotRes = $this->postJson('/api/forgot-password', [
            'identifier' => $email,
        ]);

        $forgotRes->assertStatus(200);
        $otp = $forgotRes->json('data.debug_otp');
        $this->assertNotEmpty($otp);

        $verifyRes = $this->postJson('/api/verify-otp', [
            'identifier' => $email,
            'otp'        => $otp,
        ]);
        $verifyRes->assertStatus(200);

        $resetRes = $this->postJson('/api/reset-password', [
            'identifier'            => $email,
            'otp'                   => $otp,
            'password'              => 'newpass123',
            'password_confirmation' => 'newpass123',
        ]);
        $resetRes->assertStatus(200);

        $loginRes = $this->postJson('/api/login', [
            'identifier' => $email,
            'password'   => 'newpass123',
        ]);
        $loginRes->assertStatus(200);
    }
}
