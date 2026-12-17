<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Category;
use App\Models\Donation;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardStatsApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_me_returns_zero_stats_for_user_without_donations(): void
    {
        $user = User::create([
            'name'          => 'Donatur Baru',
            'email'         => 'baru_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/me');

        $response->assertStatus(200)
            ->assertJsonPath('data.name', 'Donatur Baru')
            ->assertJsonPath('data.total_donated', 0)
            ->assertJsonPath('data.campaigns_supported', 0);
    }

    public function test_me_calculates_paid_total_and_distinct_campaigns_only_for_logged_in_user(): void
    {
        $operator = User::create([
            'name'          => 'Operator Test',
            'email'         => 'op_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'operator',
            'is_active'     => true,
        ]);

        $donor = User::create([
            'name'          => 'Siti Aisyah',
            'email'         => 'siti_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $otherDonor = User::create([
            'name'          => 'Donatur Lain',
            'email'         => 'other_' . uniqid() . '@benevo.org',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        $category = Category::first() ?? Category::create([
            'name' => 'Sosial',
            'slug' => 'sosial-' . uniqid(),
        ]);

        $campaign1 = Campaign::create([
            'operator_id'   => $operator->user_id,
            'category_id'   => $category->category_id,
            'title'         => 'Kampanye Satu',
            'slug'          => 'kampanye-satu-' . uniqid(),
            'description'   => 'Deskripsi kampanye satu',
            'target_amount' => 10000000,
            'start_date'    => now()->toDateString(),
            'end_date'      => now()->addDays(30)->toDateString(),
            'status'        => 'active',
        ]);

        $campaign2 = Campaign::create([
            'operator_id'   => $operator->user_id,
            'category_id'   => $category->category_id,
            'title'         => 'Kampanye Dua',
            'slug'          => 'kampanye-dua-' . uniqid(),
            'description'   => 'Deskripsi kampanye dua',
            'target_amount' => 10000000,
            'start_date'    => now()->toDateString(),
            'end_date'      => now()->addDays(30)->toDateString(),
            'status'        => 'active',
        ]);

        // Two paid donations to campaign 1 + one paid donation to campaign 2
        Donation::create([
            'campaign_id' => $campaign1->campaign_id,
            'donor_id'    => $donor->user_id,
            'donor_name'  => $donor->name,
            'donor_email' => $donor->email,
            'amount'      => 100000,
            'status'      => Donation::STATUS_PAID,
        ]);

        Donation::create([
            'campaign_id' => $campaign1->campaign_id,
            'donor_id'    => $donor->user_id,
            'donor_name'  => $donor->name,
            'donor_email' => $donor->email,
            'amount'      => 50000,
            'status'      => Donation::STATUS_PAID,
        ]);

        Donation::create([
            'campaign_id' => $campaign2->campaign_id,
            'donor_id'    => $donor->user_id,
            'donor_name'  => $donor->name,
            'donor_email' => $donor->email,
            'amount'      => 200000,
            'status'      => Donation::STATUS_PAID,
        ]);

        // Pending donation should NOT be counted
        Donation::create([
            'campaign_id' => $campaign2->campaign_id,
            'donor_id'    => $donor->user_id,
            'donor_name'  => $donor->name,
            'donor_email' => $donor->email,
            'amount'      => 500000,
            'status'      => Donation::STATUS_PENDING,
        ]);

        // Other user's paid donation should NOT be counted
        Donation::create([
            'campaign_id' => $campaign2->campaign_id,
            'donor_id'    => $otherDonor->user_id,
            'donor_name'  => $otherDonor->name,
            'donor_email' => $otherDonor->email,
            'amount'      => 999000,
            'status'      => Donation::STATUS_PAID,
        ]);

        Sanctum::actingAs($donor);

        $response = $this->getJson('/api/me');

        $response->assertStatus(200)
            ->assertJsonPath('data.name', 'Siti Aisyah')
            ->assertJsonPath('data.total_donated', 350000)
            ->assertJsonPath('data.campaigns_supported', 2);
    }
}
