<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Category;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class CampaignSearchApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_filter_campaigns_by_category_id_and_name(): void
    {
        $category = Category::where('category_name', 'Bencana Alam')->firstOrFail();

        $byId = $this->getJson("/api/campaigns?kategori={$category->category_id}");
        $byId->assertStatus(200);
        foreach ($byId->json('data') as $item) {
            $this->assertSame($category->category_id, $item['category_id']);
        }

        $byName = $this->getJson('/api/campaigns?kategori=Bencana');
        $byName->assertStatus(200);
        $this->assertNotEmpty($byName->json('data'));
        foreach ($byName->json('data') as $item) {
            $this->assertStringContainsStringIgnoringCase('Bencana', $item['category_name']);
        }

        $emptyCategory = $this->getJson('/api/campaigns?kategori=' . urlencode('Panti Asuhan'));
        $emptyCategory->assertStatus(200)
            ->assertExactJson([
                'data' => [],
                'meta' => [
                    'page' => 1,
                    'last_page' => 1,
                    'total' => 0,
                ],
            ]);
    }

    public function test_search_campaigns_by_keyword(): void
    {
        $response = $this->getJson('/api/campaigns?cari=NTT');
        $response->assertStatus(200);
        $data = $response->json('data');
        $this->assertNotEmpty($data);
        $titles = array_column($data, 'title');
        $this->assertTrue(
            collect($titles)->contains(fn ($t) => stripos($t, 'NTT') !== false)
        );
    }

    public function test_sort_campaigns_by_terbaru_terlama_and_jumlah_donasi(): void
    {
        $terbaru = $this->getJson('/api/campaigns?urutkan=terbaru&limit=20');
        $terbaru->assertStatus(200);

        $terlama = $this->getJson('/api/campaigns?urutkan=terlama&limit=20');
        $terlama->assertStatus(200);

        $terbaruIds = array_column($terbaru->json('data'), 'campaign_id');
        $terlamaIds = array_column($terlama->json('data'), 'campaign_id');
        if (count($terbaruIds) > 1) {
            $this->assertNotSame($terbaruIds[0], $terlamaIds[0]);
        }

        $byDonation = $this->getJson('/api/campaigns?urutkan=jumlah_donasi&limit=20');
        $byDonation->assertStatus(200);
        $amounts = array_column($byDonation->json('data'), 'dana_terkumpul');
        $sorted = $amounts;
        rsort($sorted);
        $this->assertSame($sorted, $amounts);
    }

    public function test_filter_campaigns_by_status_kondisi_and_penggalang(): void
    {
        $cancelled = $this->getJson('/api/campaigns?status=cancelled');
        $cancelled->assertStatus(200);
        foreach ($cancelled->json('data') as $item) {
            $this->assertSame('cancelled', $item['status']);
        }

        $all = $this->getJson('/api/campaigns?status=all&limit=50');
        $all->assertStatus(200);
        $statuses = array_unique(array_column($all->json('data'), 'status'));
        $this->assertContains('active', $statuses);

        $berjalan = $this->getJson('/api/campaigns?kondisi=berjalan');
        $berjalan->assertStatus(200);
        foreach ($berjalan->json('data') as $item) {
            $this->assertSame('active', $item['status']);
        }

        $benevoOnly = $this->getJson('/api/campaigns?penggalang=benevo');
        $benevoOnly->assertStatus(200);
        foreach ($benevoOnly->json('data') as $item) {
            $this->assertSame('admin', $item['operator_role']);
        }
    }
}
