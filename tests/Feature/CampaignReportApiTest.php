<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\CampaignReport;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CampaignReportApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_can_fetch_report_reasons(): void
    {
        $response = $this->getJson('/api/report-reasons');

        $response->assertStatus(200)
            ->assertJsonStructure(['data'])
            ->assertJsonFragment(['Dugaan Penyalahgunaan Dana']);
    }

    public function test_unauthenticated_user_cannot_report_campaign(): void
    {
        $campaign = Campaign::firstOrFail();

        $response = $this->postJson("/api/campaigns/{$campaign->campaign_id}/report", [
            'reason' => 'Dugaan penyalahgunaan Dana',
            'description' => 'Dana tidak transparan',
        ]);

        $response->assertStatus(401);
    }

    public function test_authenticated_donor_can_report_campaign_and_persist_to_database(): void
    {
        $donor = User::where('role', 'donatur')->firstOrFail();
        $campaign = Campaign::whereNotIn('campaign_id', function ($query) use ($donor) {
            $query->select('campaign_id')
                ->from('campaign_reports')
                ->where('user_id', $donor->user_id)
                ->where('status', 'pending');
        })->firstOrFail();

        Sanctum::actingAs($donor);

        $response = $this->postJson("/api/campaigns/{$campaign->campaign_id}/report", [
            'reason' => 'Dugaan penyalahgunaan Dana',
            'description' => 'Laporan uji integrasi backend',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('message', 'Laporan kampanye berhasil dikirim dan akan ditinjau admin.')
            ->assertJsonPath('data.campaign_id', $campaign->campaign_id)
            ->assertJsonPath('data.user_id', $donor->user_id)
            ->assertJsonPath('data.reason', 'Dugaan penyalahgunaan Dana')
            ->assertJsonPath('data.description', 'Laporan uji integrasi backend')
            ->assertJsonPath('data.status', 'pending');

        $this->assertDatabaseHas('campaign_reports', [
            'user_id' => $donor->user_id,
            'campaign_id' => $campaign->campaign_id,
            'reason' => 'Dugaan penyalahgunaan Dana',
            'description' => 'Laporan uji integrasi backend',
            'status' => 'pending',
        ]);

        // Duplicate pending report for the same campaign is rejected
        $duplicate = $this->postJson("/api/campaigns/{$campaign->campaign_id}/report", [
            'reason' => 'Indikasi Kampanye Palsu',
            'description' => 'Coba lapor ulang',
        ]);
        $duplicate->assertStatus(422);

        // Donor can fetch their own reports
        $myReports = $this->getJson('/api/my-reports');
        $myReports->assertStatus(200)
            ->assertJsonFragment([
                'campaign_id' => $campaign->campaign_id,
                'reason' => 'Dugaan penyalahgunaan Dana',
                'status' => 'pending',
            ]);
    }

    public function test_report_validation_and_missing_campaign(): void
    {
        $donor = User::where('role', 'donatur')->firstOrFail();
        Sanctum::actingAs($donor);

        $notFound = $this->postJson('/api/campaigns/9999999/report', [
            'reason' => 'Lainnya',
        ]);
        $notFound->assertStatus(404);

        $campaign = Campaign::firstOrFail();
        $invalid = $this->postJson("/api/campaigns/{$campaign->campaign_id}/report", [
            'description' => 'Tanpa reason',
        ]);
        $invalid->assertStatus(422)
            ->assertJsonValidationErrors(['reason']);
    }
}
