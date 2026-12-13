<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class OperatorAuthTest extends TestCase
{
    use DatabaseTransactions;

    private User $operatorUser;
    private User $donorUser;
    private User $inactiveOperator;

    protected function setUp(): void
    {
        parent::setUp();

        $this->operatorUser = User::create([
            'name' => 'Operator Test',
            'email' => 'operator.stage2.test@benevo.test',
            'phone' => '081234567890',
            'password_hash' => Hash::make('OperatorPass123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->donorUser = User::create([
            'name' => 'Donatur Test',
            'email' => 'donatur.stage2.test@benevo.test',
            'phone' => '081298765432',
            'password_hash' => Hash::make('DonaturPass123!'),
            'role' => 'donatur',
            'is_active' => true,
        ]);

        $this->inactiveOperator = User::create([
            'name' => 'Inactive Operator',
            'email' => 'inactive.operator.test@benevo.test',
            'phone' => '081200000000',
            'password_hash' => Hash::make('OperatorPass123!'),
            'role' => 'operator',
            'is_active' => false,
        ]);
    }

    public function test_operator_can_login_check_me_and_logout(): void
    {
        $login = $this->postJson('/api/login', [
            'email' => $this->operatorUser->email,
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ]);

        $login->assertStatus(200)
            ->assertJsonStructure([
                'message',
                'token',
                'user' => ['user_id', 'name', 'email', 'phone', 'role'],
            ])
            ->assertJsonPath('user.role', 'operator')
            ->assertJsonPath('user.phone', '081234567890');

        $token = $login->json('token');

        $this->withToken($token)
            ->getJson('/api/me')
            ->assertStatus(200)
            ->assertJsonPath('user.email', $this->operatorUser->email)
            ->assertJsonPath('user.role', 'operator');

        $this->withToken($token)
            ->getJson('/api/operator/me')
            ->assertStatus(200)
            ->assertJsonPath('user.user_id', $this->operatorUser->user_id);

        $this->withToken($token)
            ->postJson('/api/logout')
            ->assertStatus(200);

        $this->app['auth']->forgetGuards();

        $this->withToken($token)
            ->getJson('/api/me')
            ->assertStatus(401);
    }

    public function test_wrong_password_or_non_operator_login_is_rejected(): void
    {
        $this->postJson('/api/login', [
            'email' => $this->operatorUser->email,
            'password' => 'WrongPassword!',
            'role' => 'operator',
        ])->assertStatus(401);

        $this->postJson('/api/login', [
            'email' => $this->donorUser->email,
            'password' => 'DonaturPass123!',
            'role' => 'operator',
        ])->assertStatus(401);

        $this->postJson('/api/login', [
            'email' => $this->inactiveOperator->email,
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ])->assertStatus(401);
    }

    public function test_donor_login_still_works_and_cannot_access_operator_endpoint(): void
    {
        $donorLogin = $this->postJson('/api/login', [
            'email' => $this->donorUser->email,
            'password' => 'DonaturPass123!',
            'role' => 'donatur',
        ]);

        $donorLogin->assertStatus(200)
            ->assertJsonPath('user.role', 'donatur');

        $donorToken = $donorLogin->json('token');

        $this->withToken($donorToken)
            ->getJson('/api/me')
            ->assertStatus(200)
            ->assertJsonPath('user.role', 'donatur');

        $this->withToken($donorToken)
            ->getJson('/api/operator/me')
            ->assertStatus(403);
    }

    public function test_invalid_or_missing_token_returns_401(): void
    {
        $this->getJson('/api/operator/me')->assertStatus(401);

        $this->withToken('invalid-token-123')
            ->getJson('/api/operator/me')
            ->assertStatus(401);
    }
}
