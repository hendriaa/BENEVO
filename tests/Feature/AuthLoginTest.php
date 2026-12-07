<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class AuthLoginTest extends TestCase
{
    private User $admin;
    private User $operator;
    private User $inactiveOperator;
    private User $donatur;

    protected function setUp(): void
    {
        parent::setUp();

        Config::set('database.default', 'sqlite');
        Config::set('database.connections.sqlite.database', ':memory:');
        DB::purge('sqlite');

        Schema::create('users', function (Blueprint $table) {
            $table->bigIncrements('user_id');
            $table->string('name', 100);
            $table->string('email', 150)->unique();
            $table->string('phone', 20)->nullable();
            $table->string('password_hash', 255);
            $table->string('role', 20)->default('donatur');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('categories', function (Blueprint $table) {
            $table->bigIncrements('category_id');
            $table->string('category_name', 100)->unique();
            $table->text('description')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('campaigns', function (Blueprint $table) {
            $table->bigIncrements('campaign_id');
            $table->unsignedBigInteger('category_id');
            $table->unsignedBigInteger('operator_id');
            $table->string('title', 200);
            $table->string('slug', 220)->unique();
            $table->text('description');
            $table->decimal('target_amount', 15, 2);
            $table->date('start_date');
            $table->date('end_date')->nullable();
            $table->string('cover_image_url', 500)->nullable();
            $table->string('status', 20)->default('draft');
            $table->timestamps();
        });

        Schema::create('donations', function (Blueprint $table) {
            $table->bigIncrements('donation_id');
            $table->unsignedBigInteger('campaign_id');
            $table->unsignedBigInteger('donor_id')->nullable();
            $table->string('donor_name', 100);
            $table->string('donor_email', 150)->nullable();
            $table->decimal('amount', 15, 2);
            $table->text('donor_message')->nullable();
            $table->boolean('is_anonymous')->default(false);
            $table->string('status', 20)->default('pending');
            $table->timestamps();
        });

        RateLimiter::clear('admin@benevo.org|127.0.0.1');
        RateLimiter::clear('operator@benevo.org|127.0.0.1');
        RateLimiter::clear('tidakada@benevo.org|127.0.0.1');

        $this->admin = User::create([
            'name' => 'Admin Test',
            'email' => 'admin@benevo.org',
            'password_hash' => Hash::make('AdminPass123!'),
            'role' => 'admin',
            'is_active' => true,
        ]);

        $this->operator = User::create([
            'name' => 'Operator Test',
            'email' => 'operator@benevo.org',
            'password_hash' => Hash::make('OperatorPass123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->inactiveOperator = User::create([
            'name' => 'Inactive Operator',
            'email' => 'nonaktif@benevo.org',
            'password_hash' => Hash::make('OperatorPass123!'),
            'role' => 'operator',
            'is_active' => false,
        ]);

        $this->donatur = User::create([
            'name' => 'Donatur Test',
            'email' => 'donatur@benevo.org',
            'password_hash' => Hash::make('DonaturPass123!'),
            'role' => 'donatur',
            'is_active' => true,
        ]);
    }

    public function test_1_admin_can_login_with_valid_email_and_user_id(): void
    {
        $oldSessionId = session()->getId();

        $response = $this->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'AdminPass123!',
            'role' => 'admin',
        ]);

        $response->assertRedirect(route('dashboard'));
        $this->assertAuthenticatedAs($this->admin);
        $this->assertNotEquals($oldSessionId, session()->getId());

        $dashboard = $this->get(route('dashboard'));
        $dashboard->assertOk();
        $this->assertStringContainsString('no-store', (string) $dashboard->headers->get('Cache-Control'));

        // Login menggunakan user_id juga berhasil
        $this->post('/logout');
        $responseById = $this->post('/login', [
            'email' => (string) $this->admin->user_id,
            'password' => 'AdminPass123!',
            'role' => 'admin',
        ]);

        $responseById->assertRedirect(route('dashboard'));
        $this->assertAuthenticatedAs($this->admin);
    }

    public function test_2_operator_can_login_with_valid_email_and_user_id(): void
    {
        $oldSessionId = session()->getId();

        $response = $this->post('/login', [
            'email' => 'operator@benevo.org',
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ]);

        $response->assertRedirect(route('operator.dashboard'));
        $this->assertAuthenticatedAs($this->operator);
        $this->assertNotEquals($oldSessionId, session()->getId());

        $dashboard = $this->get(route('operator.dashboard'));
        $dashboard->assertOk();
        $this->assertStringContainsString('no-store', (string) $dashboard->headers->get('Cache-Control'));

        // Login menggunakan user_id juga berhasil
        $this->post('/logout');
        $responseById = $this->post('/login', [
            'email' => (string) $this->operator->user_id,
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ]);

        $responseById->assertRedirect(route('operator.dashboard'));
        $this->assertAuthenticatedAs($this->operator);
    }

    public function test_3_login_fails_with_wrong_password(): void
    {
        $response = $this->from('/login')->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'PasswordSalah!',
            'role' => 'admin',
        ]);

        $response->assertRedirect('/login');
        $response->assertSessionHasErrors('email');
        $this->assertGuest();
    }

    public function test_4_login_fails_with_unregistered_account_using_generic_error(): void
    {
        $wrongPass = $this->from('/login')->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'Salah123',
            'role' => 'admin',
        ]);
        $wrongPassMessage = session('errors')->first('email');

        $this->flushSession();

        $unregistered = $this->from('/login')->post('/login', [
            'email' => 'tidakada@benevo.org',
            'password' => 'Sembarang123',
            'role' => 'operator',
        ]);

        $unregistered->assertRedirect('/login');
        $unregistered->assertSessionHasErrors('email');
        $this->assertSame($wrongPassMessage, session('errors')->first('email'));
        $this->assertGuest();
    }

    public function test_5_admin_cannot_access_operator_only_pages(): void
    {
        $this->actingAs($this->admin);

        $this->get(route('operator.dashboard'))->assertForbidden();
        $this->get(route('operator.rekapitulasi-dana'))->assertForbidden();
        $this->get(route('operator.buat-kampanye'))->assertForbidden();
        $this->get(route('operator.catatan-pengeluaran-donasi'))->assertForbidden();

        // Halaman admin dan bersama tetap dapat diakses
        $this->get(route('dashboard'))->assertOk();
        $this->get(route('kelola-akun-operator'))->assertOk();
        $this->get(route('manajemen-kampanye'))->assertOk();
    }

    public function test_6_operator_cannot_access_admin_only_pages(): void
    {
        $this->actingAs($this->operator);

        // Root URL / mengarahkan operator ke dashboard operator, sementara halaman admin tetap 403
        $this->get(route('beranda'))->assertRedirect(route('operator.dashboard'));
        $this->get(route('dashboard'))->assertForbidden();
        $this->get(route('kelola-akun-operator'))->assertForbidden();
        $this->get(route('pengajuan-kampanye'))->assertForbidden();
        $this->get(route('detail-pengajuan-kampanye'))->assertForbidden();

        // Halaman operator dan bersama (sesuai menu sidebar operator) dapat diakses
        $this->get(route('operator.dashboard'))->assertOk();
        $this->get(route('manajemen-kampanye'))->assertOk();
        $this->get(route('donatur'))->assertOk();
        $this->get(route('rekapitulasi-dana'))->assertOk();
        $this->get(route('buat-kampanye'))->assertOk();
        $this->get(route('catatan-pengeluaran-donasi'))->assertOk();
    }

    public function test_7_guest_cannot_access_dashboards_and_is_redirected_to_login(): void
    {
        $this->get(route('beranda'))->assertRedirect(route('login'));
        $this->get(route('dashboard'))->assertRedirect(route('login'));
        $this->get(route('kelola-akun-operator'))->assertRedirect(route('login'));
        $this->get(route('operator.dashboard'))->assertRedirect(route('login'));
        $this->get(route('manajemen-kampanye'))->assertRedirect(route('login'));
    }

    public function test_8_admin_can_logout_and_session_is_invalidated(): void
    {
        $this->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'AdminPass123!',
            'role' => 'admin',
        ]);

        $sessionIdBeforeLogout = session()->getId();

        $logoutResponse = $this->post(route('logout'));

        $logoutResponse->assertRedirect(route('login'));
        $this->assertGuest();
        $this->assertNotEquals($sessionIdBeforeLogout, session()->getId());
    }

    public function test_9_operator_can_logout_and_session_is_invalidated(): void
    {
        $this->post('/login', [
            'email' => 'operator@benevo.org',
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ]);

        $sessionIdBeforeLogout = session()->getId();

        $logoutResponse = $this->post(route('logout'));

        $logoutResponse->assertRedirect(route('login'));
        $this->assertGuest();
        $this->assertNotEquals($sessionIdBeforeLogout, session()->getId());
    }

    public function test_10_users_cannot_access_dashboard_after_logout(): void
    {
        // Admin login -> logout -> akses dashboard ditolak
        $this->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'AdminPass123!',
            'role' => 'admin',
        ]);
        $this->get(route('dashboard'))->assertOk();
        $this->post(route('logout'))->assertRedirect(route('login'));

        $afterAdminLogout = $this->get(route('dashboard'));
        $afterAdminLogout->assertRedirect(route('login'));

        // Operator login -> logout -> akses dashboard ditolak
        $this->post('/login', [
            'email' => 'operator@benevo.org',
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ]);
        $this->get(route('operator.dashboard'))->assertOk();
        $this->post(route('logout'))->assertRedirect(route('login'));

        $afterOperatorLogout = $this->get(route('operator.dashboard'));
        $afterOperatorLogout->assertRedirect(route('login'));
    }

    public function test_role_mismatch_inactive_and_donatur_accounts_are_rejected(): void
    {
        // Admin mencoba login lewat tab Operator
        $this->from('/login')->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'AdminPass123!',
            'role' => 'operator',
        ])->assertSessionHasErrors('email');
        $this->assertGuest();

        // Akun nonaktif tidak bisa login
        $this->from('/login')->post('/login', [
            'email' => 'nonaktif@benevo.org',
            'password' => 'OperatorPass123!',
            'role' => 'operator',
        ])->assertSessionHasErrors('email');
        $this->assertGuest();

        // Akun donatur tidak bisa login ke portal Admin/Operator
        $this->from('/login')->post('/login', [
            'email' => 'donatur@benevo.org',
            'password' => 'DonaturPass123!',
            'role' => 'operator',
        ])->assertSessionHasErrors('email');
        $this->assertGuest();
    }

    public function test_authenticated_user_visiting_login_redirects_to_own_dashboard(): void
    {
        $this->actingAs($this->admin);
        $this->get(route('login'))->assertRedirect(route('dashboard'));

        $this->actingAs($this->operator);
        $this->get(route('login'))->assertRedirect(route('operator.dashboard'));
    }

    public function test_login_is_rate_limited_after_repeated_failures(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->from('/login')->post('/login', [
                'email' => 'admin@benevo.org',
                'password' => 'SalahTerus',
                'role' => 'admin',
            ])->assertSessionHasErrors('email');
        }

        // Percobaan ke-6 tetap ditolak walau password benar karena rate limit aktif
        $this->from('/login')->post('/login', [
            'email' => 'admin@benevo.org',
            'password' => 'AdminPass123!',
            'role' => 'admin',
        ])->assertSessionHasErrors('email');

        $this->assertGuest();
    }
}
