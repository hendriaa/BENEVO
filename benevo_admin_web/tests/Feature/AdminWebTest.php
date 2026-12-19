<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AdminWebTest extends TestCase
{
    use DatabaseTransactions;

    private function createAdmin(): User
    {
        return User::create([
            'name'          => 'Admin Uji',
            'email'         => 'admin_uji_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'admin',
            'is_active'     => true,
        ]);
    }

    public function test_f012_admin_can_view_dashboard_and_rekapitulasi_dana(): void
    {
        $admin = $this->createAdmin();

        $this->actingAs($admin)
            ->get('/dashboard')
            ->assertStatus(200)
            ->assertSee('Total Dana Terkumpul');

        $this->actingAs($admin)
            ->get('/rekapitulasi-dana')
            ->assertStatus(200);
    }

    public function test_f013_and_f015_admin_can_freeze_campaign_and_auto_suspend_operator_after_three_problems(): void
    {
        $admin = $this->createAdmin();
        $operator = User::create([
            'name'          => 'Operator Bermasalah',
            'email'         => 'op_problem_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $catId = DB::table('categories')->value('category_id') ?? DB::table('categories')->insertGetId([
            'category_name' => 'Sosial ' . uniqid(),
            'is_active'     => 1,
        ]);

        // 2 kampanye bermasalah sebelumnya
        for ($i = 1; $i <= 2; $i++) {
            DB::table('campaigns')->insert([
                'category_id'   => $catId,
                'operator_id'   => $operator->user_id,
                'title'         => "Kampanye Masalah $i",
                'slug'          => 'kampanye-masalah-' . $i . '-' . uniqid(),
                'description'   => 'Deskripsi',
                'target_amount' => 1000000,
                'start_date'    => now()->toDateString(),
                'status'        => 'cancelled',
            ]);
        }

        // Kampanye ke-3 yang dilaporkan
        $campaignId = DB::table('campaigns')->insertGetId([
            'category_id'   => $catId,
            'operator_id'   => $operator->user_id,
            'title'         => 'Kampanye Melanggar Ketentuan',
            'slug'          => 'kampanye-melanggar-' . uniqid(),
            'description'   => 'Deskripsi',
            'target_amount' => 1000000,
            'start_date'    => now()->toDateString(),
            'status'        => 'active',
        ]);

        DB::table('campaign_reports')->insert([
            'user_id'     => $admin->user_id,
            'campaign_id' => $campaignId,
            'reason'      => 'Indikasi Kampanye palsu',
            'description' => 'Bukti tidak valid',
            'status'      => 'pending',
        ]);

        $this->actingAs($admin)
            ->get('/kampanye-ditinjau')
            ->assertStatus(200)
            ->assertSee('Kampanye Melanggar Ketentuan');

        $this->actingAs($admin)
            ->post("/kampanye/{$campaignId}/bekukan", ['reason' => 'Terbukti melanggar'])
            ->assertRedirect(route('kampanye-ditinjau'));

        $this->assertDatabaseHas('campaigns', [
            'campaign_id' => $campaignId,
            'status'      => 'cancelled',
        ]);

        // F015: Operator otomatis ditangguhkan setelah >= 3 kampanye bermasalah
        $this->assertDatabaseHas('users', [
            'user_id'   => $operator->user_id,
            'is_active' => 0,
        ]);
    }

    public function test_f014_admin_can_approve_and_reject_payout_requests(): void
    {
        $admin = $this->createAdmin();
        $operator = User::create([
            'name'          => 'Operator Pencairan',
            'email'         => 'op_payout_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $catId = DB::table('categories')->value('category_id') ?? DB::table('categories')->insertGetId([
            'category_name' => 'Sosial ' . uniqid(),
            'is_active'     => 1,
        ]);

        $campaignId = DB::table('campaigns')->insertGetId([
            'category_id'   => $catId,
            'operator_id'   => $operator->user_id,
            'title'         => 'Kampanye Pencairan Uji',
            'slug'          => 'kampanye-pencairan-' . uniqid(),
            'description'   => 'Deskripsi',
            'target_amount' => 5000000,
            'start_date'    => now()->toDateString(),
            'status'        => 'active',
        ]);

        $reqId = DB::table('payout_requests')->insertGetId([
            'user_id'     => $operator->user_id,
            'campaign_id' => $campaignId,
            'amount'      => 250000,
            'reason'      => 'Pembelian logistik',
            'status'      => 'pending',
        ]);

        $this->actingAs($admin)
            ->get("/peninjauan-pencairan-dana?id={$reqId}")
            ->assertStatus(200)
            ->assertSee('Kampanye Pencairan Uji');

        $this->actingAs($admin)
            ->post("/peninjauan-pencairan-dana/{$reqId}/setujui")
            ->assertRedirect(route('peninjauan-pencairan-dana'));

        $this->assertDatabaseHas('payout_requests', [
            'id'     => $reqId,
            'status' => 'approved',
        ]);
        $this->assertDatabaseHas('payout_transactions', [
            'campaign_id' => $campaignId,
            'amount'      => 250000,
            'status'      => 'success',
        ]);
    }

    public function test_f015_admin_can_view_update_and_suspend_operator(): void
    {
        $admin = $this->createAdmin();
        $operator = User::create([
            'name'          => 'Operator Lama',
            'email'         => 'op_edit_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $this->actingAs($admin)
            ->get('/kelola-akun-operator')
            ->assertStatus(200)
            ->assertSee('Operator Lama');

        $this->actingAs($admin)
            ->put("/kelola-akun-operator/{$operator->user_id}", [
                'name'  => 'Operator Baru',
                'email' => $operator->email,
                'phone' => '081234567899',
            ])
            ->assertRedirect(route('kelola-akun-operator'));

        $this->assertDatabaseHas('users', [
            'user_id' => $operator->user_id,
            'name'    => 'Operator Baru',
        ]);

        $this->actingAs($admin)
            ->post("/tangguhkan-operator/{$operator->user_id}")
            ->assertRedirect(route('kelola-akun-operator'));

        $this->assertDatabaseHas('users', [
            'user_id'   => $operator->user_id,
            'is_active' => 0,
        ]);
    }

    public function test_all_admin_web_pages_render_successfully_when_authenticated(): void
    {
        $admin = $this->createAdmin();

        $routes = [
            '/dashboard',
            '/rekapitulasi-dana',
            '/peninjauan-pencairan-dana',
            '/manajemen-kampanye',
            '/donatur',
            '/kelola-akun-operator',
            '/pendaftaran-operator',
            '/detail-pendaftaran-operator',
            '/pengajuan-kampanye',
            '/detail-pengajuan-kampanye',
            '/tangguhkan-operator',
            '/operator-refund',
            '/kampanye-ditinjau',
            '/detail-peninjauan-kampanye',
        ];

        foreach ($routes as $path) {
            $response = $this->actingAs($admin)->get($path);
            $this->assertSame(
                200,
                $response->status(),
                "Route {$path} returned {$response->status()}: " . ($response->exception?->getMessage() ?? '')
            );
        }
    }
}
