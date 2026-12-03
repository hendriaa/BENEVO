<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthWebTest extends TestCase
{
    use DatabaseTransactions;

    public function test_admin_can_login_and_logout_on_web(): void
    {
        $admin = User::create([
            'name'          => 'Web Admin',
            'email'         => 'webadmin_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'admin',
            'is_active'     => true,
        ]);

        $response = $this->post('/login', [
            'email'    => $admin->email,
            'password' => 'password123',
            'role'     => 'admin',
        ]);

        $response->assertRedirect(route('dashboard'));
        $this->assertAuthenticatedAs($admin);

        $logoutResponse = $this->post('/logout');
        $logoutResponse->assertRedirect(route('login'));
        $this->assertGuest();
    }

    public function test_operator_can_login_and_logout_on_web(): void
    {
        $operator = User::create([
            'name'          => 'Web Operator',
            'email'         => 'weboperator_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $response = $this->post('/login', [
            'email'    => $operator->email,
            'password' => 'password123',
            'role'     => 'operator',
        ]);

        $response->assertRedirect(route('operator.dashboard'));
        $this->assertAuthenticatedAs($operator);

        $logoutResponse = $this->post('/logout');
        $logoutResponse->assertRedirect(route('login'));
        $this->assertGuest();
    }
}
