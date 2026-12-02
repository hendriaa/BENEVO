<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class DonationApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_donatur_can_create_and_confirm_donation_with_celengan(): void
    {
        $donatur = User::create([
            'name'          => 'Donatur Uji',
            'email'         => 'donatur_uji_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $operatorId = DB::table('users')->where('role', 'operator')->value('user_id') ?? $donatur->user_id;
        $categoryId = DB::table('categories')->value('category_id');
        if (!$categoryId) {
            $categoryId = DB::table('categories')->insertGetId([
                'category_name' => 'Bencana ' . uniqid(),
                'is_active'     => 1,
            ]);
        }

        $campaignId = DB::table('campaigns')->insertGetId([
            'category_id'   => $categoryId,
            'operator_id'   => $operatorId,
            'title'         => 'Kampanye Uji Donasi',
            'slug'          => 'kampanye-uji-' . uniqid(),
            'description'   => 'Deskripsi kampanye uji',
            'target_amount' => 1000000,
            'start_date'    => now()->toDateString(),
            'status'        => 'active',
        ]);

        DB::table('celengan_wallets')->insert([
            'user_id' => $donatur->user_id,
            'balance' => 25000,
        ]);

        $token = $donatur->createToken('test-device')->plainTextToken;

        $createRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/donations', [
                'campaign_id'    => $campaignId,
                'amount'         => 100000,
                'payment_method' => 'QRIS',
                'use_celengan'   => true,
            ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.amount', 100000)
            ->assertJsonPath('data.celengan_used', 25000)
            ->assertJsonPath('data.payable_amount', 75000)
            ->assertJsonPath('data.status', 'pending');

        $donationId = $createRes->json('data.donation_id');

        $confirmRes = $this->postJson("/api/donations/{$donationId}/confirm");
        $confirmRes->assertStatus(200)
            ->assertJsonPath('data.status', 'paid');

        $this->assertDatabaseHas('donations', [
            'donation_id' => $donationId,
            'status'      => 'paid',
        ]);
        $this->assertDatabaseHas('celengan_wallets', [
            'user_id' => $donatur->user_id,
            'balance' => 0.00,
        ]);

        $celenganRes = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/celengan');
        $celenganRes->assertStatus(200)
            ->assertJsonPath('data.balance', 0)
            ->assertJsonPath('data.transactions.0.type', 'debit');
    }
}
