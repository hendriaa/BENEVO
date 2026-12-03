<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class CampaignApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_categories_campaigns_detail_and_penggunaan_dana_endpoints(): void
    {
        $operator = User::create([
            'name'          => 'Operator Uji',
            'email'         => 'op_uji_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $categoryId = DB::table('categories')->insertGetId([
            'category_name' => 'Pendidikan Uji ' . uniqid(),
            'description'   => 'Bantuan pendidikan uji',
            'is_active'     => 1,
        ]);

        $campaignId = DB::table('campaigns')->insertGetId([
            'category_id'   => $categoryId,
            'operator_id'   => $operator->user_id,
            'title'         => 'Kampanye Pendidikan Pelosok',
            'slug'          => 'kampanye-pendidikan-' . uniqid(),
            'description'   => 'Deskripsi kampanye pendidikan',
            'target_amount' => 5000000,
            'start_date'    => now()->toDateString(),
            'end_date'      => now()->addDays(10)->toDateString(),
            'status'        => 'active',
        ]);

        DB::table('payout_transactions')->insert([
            'campaign_id'             => $campaignId,
            'created_by'              => $operator->user_id,
            'provider'                => 'bank_transfer',
            'external_transaction_id' => 'PO-' . uniqid(),
            'recipient_name'          => 'Sekolah Pelosok',
            'amount'                  => 150000,
            'description'             => 'Pembelian buku tulis',
            'status'                  => 'success',
            'paid_at'                 => now(),
        ]);

        $catRes = $this->getJson('/api/categories');
        $catRes->assertStatus(200)
            ->assertJsonStructure(['data' => [['category_id', 'category_name', 'description']]]);

        $listRes = $this->getJson("/api/campaigns?kategori={$categoryId}&cari=Pelosok&urutkan=mendesak");
        $listRes->assertStatus(200)
            ->assertJsonPath('data.0.campaign_id', $campaignId)
            ->assertJsonPath('data.0.title', 'Kampanye Pendidikan Pelosok');

        $detailRes = $this->getJson("/api/campaigns/{$campaignId}");
        $detailRes->assertStatus(200)
            ->assertJsonPath('data.campaign_id', $campaignId)
            ->assertJsonPath('data.penggalang', 'Operator Uji')
            ->assertJsonPath('data.jumlah_pencairan', 1);

        $payoutRes = $this->getJson("/api/campaigns/{$campaignId}/penggunaan-dana");
        $payoutRes->assertStatus(200)
            ->assertJsonPath('data.0.recipient_name', 'Sekolah Pelosok')
            ->assertJsonPath('data.0.amount', 150000);

        $notFoundRes = $this->getJson('/api/campaigns/99999999/penggunaan-dana');
        $notFoundRes->assertStatus(404);
    }
}
