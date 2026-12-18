<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\CampaignShareLink;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CampaignShareApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_can_generate_and_reuse_unique_share_link_in_database(): void
    {
        $campaign = Campaign::whereIn('status', ['active', 'completed'])->firstOrFail();
        CampaignShareLink::where('campaign_id', $campaign->campaign_id)->delete();

        $donor = User::where('role', 'donatur')->first();
        if ($donor) {
            Sanctum::actingAs($donor);
        }

        $createResponse = $this->postJson("/api/campaigns/{$campaign->campaign_id}/share");
        $createResponse->assertStatus(201)
            ->assertJsonPath('data.campaign_id', $campaign->campaign_id)
            ->assertJsonPath('data.click_count', 0)
            ->assertJsonStructure([
                'message',
                'data' => ['id', 'campaign_id', 'share_code', 'share_url', 'app_link', 'click_count'],
            ]);

        $shareCode = $createResponse->json('data.share_code');
        $this->assertNotEmpty($shareCode);

        $this->assertDatabaseHas('campaign_share_links', [
            'campaign_id' => $campaign->campaign_id,
            'share_code' => $shareCode,
        ]);

        // Requesting again returns the same unique share link
        $reuseResponse = $this->postJson("/api/campaigns/{$campaign->campaign_id}/share");
        $reuseResponse->assertStatus(200)
            ->assertJsonPath('data.share_code', $shareCode);
    }

    public function test_can_resolve_campaign_detail_by_share_code_and_increment_clicks(): void
    {
        $campaign = Campaign::whereIn('status', ['active', 'completed'])->firstOrFail();
        CampaignShareLink::where('campaign_id', $campaign->campaign_id)->delete();

        $createResponse = $this->postJson("/api/campaigns/{$campaign->campaign_id}/share");
        $shareCode = $createResponse->json('data.share_code');

        $resolveResponse = $this->getJson("/api/share/{$shareCode}");
        $resolveResponse->assertStatus(200)
            ->assertJsonPath('data.campaign_id', $campaign->campaign_id)
            ->assertJsonPath('data.title', $campaign->title)
            ->assertJsonPath('data.share_code', $shareCode)
            ->assertJsonPath('data.click_count', 1);

        $this->assertDatabaseHas('campaign_share_links', [
            'campaign_id' => $campaign->campaign_id,
            'share_code' => $shareCode,
            'click_count' => 1,
        ]);
    }

    public function test_public_web_share_route_displays_campaign_detail(): void
    {
        $campaign = Campaign::whereIn('status', ['active', 'completed'])->firstOrFail();
        CampaignShareLink::where('campaign_id', $campaign->campaign_id)->delete();

        $createResponse = $this->postJson("/api/campaigns/{$campaign->campaign_id}/share");
        $shareCode = $createResponse->json('data.share_code');

        $webResponse = $this->get("/s/{$shareCode}");
        $webResponse->assertStatus(200)
            ->assertSee($campaign->title);
    }

    public function test_invalid_campaign_or_share_code_returns_404(): void
    {
        $this->postJson('/api/campaigns/9999999/share')->assertStatus(404);
        $this->getJson('/api/share/nonexistentcode99')->assertStatus(404);
        $this->get('/s/nonexistentcode99')->assertStatus(404);
    }
}
