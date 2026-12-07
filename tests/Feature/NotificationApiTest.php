<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NotificationApiTest extends TestCase
{
    use DatabaseTransactions;

    private User $asya;
    private User $otherDonor;
    private User $operator;

    protected function setUp(): void
    {
        parent::setUp();

        $this->asya = User::where('email', 'asya@benevo.test')->firstOrFail();
        $this->otherDonor = User::where('email', 'donor.lain@benevo.test')->firstOrFail();
        $this->operator = User::where('email', 'operator.benevo@benevo.test')->firstOrFail();
    }

    public function test_unauthenticated_request_returns_401_json_even_without_accept_header(): void
    {
        $response = $this->get('/api/notifications');

        $response->assertStatus(401)
            ->assertJson(['message' => 'Unauthenticated.']);
    }

    public function test_login_and_fetch_all_four_tabs_with_pagination(): void
    {
        $login = $this->postJson('/api/login', [
            'email' => 'asya@benevo.test',
            'password' => 'Benevo123!',
        ]);

        $login->assertStatus(200)
            ->assertJsonStructure(['token', 'user' => ['user_id', 'name', 'email', 'role']]);

        Sanctum::actingAs($this->asya);

        // Tab: Semua with pagination
        $semuaPage1 = $this->getJson('/api/notifications?category=semua&per_page=5&page=1');
        $semuaPage1->assertStatus(200)
            ->assertJsonPath('active_category', 'semua')
            ->assertJsonPath('pagination.per_page', 5)
            ->assertJsonPath('pagination.current_page', 1)
            ->assertJsonCount(5, 'data')
            ->assertJsonStructure([
                'message',
                'active_category',
                'unread_count',
                'unread_by_category' => ['semua', 'riwayat', 'kabar', 'status'],
                'data' => [
                    '*' => [
                        'notification_id',
                        'user_id',
                        'category',
                        'notification_type',
                        'tanggal',
                        'tanggal_formatted',
                        'judul',
                        'deskripsi',
                        'nominal',
                        'metode_pembayaran',
                        'status',
                        'status_label',
                        'is_read',
                        'read_at',
                    ],
                ],
                'pagination' => ['current_page', 'per_page', 'total', 'last_page'],
            ]);

        // Tab: Riwayat
        $riwayat = $this->getJson('/api/notifications?category=riwayat');
        $riwayat->assertStatus(200)
            ->assertJsonPath('active_category', 'riwayat');
        foreach ($riwayat->json('data') as $item) {
            $this->assertSame('riwayat', $item['category']);
            $this->assertNotNull($item['nominal']);
            $this->assertNotNull($item['metode_pembayaran']);
        }

        // Tab: Kabar
        $kabar = $this->getJson('/api/notifications?category=kabar');
        $kabar->assertStatus(200)
            ->assertJsonPath('active_category', 'kabar');
        foreach ($kabar->json('data') as $item) {
            $this->assertSame('kabar', $item['category']);
            $this->assertNotNull($item['campaign']);
        }

        // Tab: Status (including success, pending, failed, refunded)
        $status = $this->getJson('/api/notifications?category=status');
        $status->assertStatus(200)
            ->assertJsonPath('active_category', 'status');
        $statuses = collect($status->json('data'))->pluck('status')->unique()->values()->all();
        $this->assertContains('success', $statuses);
        $this->assertContains('pending', $statuses);
        $this->assertContains('expired', $statuses);
        $this->assertContains('refunded', $statuses);
    }

    public function test_validation_rejects_invalid_category_and_per_page(): void
    {
        Sanctum::actingAs($this->asya);

        $this->getJson('/api/notifications?category=invalid_tab')
            ->assertStatus(422)
            ->assertJsonValidationErrors(['category']);

        $this->getJson('/api/notifications?per_page=999')
            ->assertStatus(422)
            ->assertJsonValidationErrors(['per_page']);
    }

    public function test_user_cannot_access_or_modify_another_users_notification(): void
    {
        $asyaNotification = Notification::forUser($this->asya->user_id)->firstOrFail();

        Sanctum::actingAs($this->otherDonor);

        $this->getJson("/api/notifications/{$asyaNotification->notification_id}")
            ->assertStatus(403);

        $this->patchJson("/api/notifications/{$asyaNotification->notification_id}/read")
            ->assertStatus(403);

        $this->patchJson("/api/notifications/{$asyaNotification->notification_id}/unread")
            ->assertStatus(403);
    }

    public function test_mark_read_unread_and_mark_all_read(): void
    {
        Sanctum::actingAs($this->asya);

        $unreadNotif = Notification::forUser($this->asya->user_id)->unread()->firstOrFail();

        $this->patchJson("/api/notifications/{$unreadNotif->notification_id}/read")
            ->assertStatus(200)
            ->assertJsonPath('data.is_read', true);

        $this->assertNotNull($unreadNotif->fresh()->read_at);

        $this->patchJson("/api/notifications/{$unreadNotif->notification_id}/unread")
            ->assertStatus(200)
            ->assertJsonPath('data.is_read', false)
            ->assertJsonPath('data.read_at', null);

        $this->patchJson('/api/notifications/read-all', ['category' => 'kabar'])
            ->assertStatus(200)
            ->assertJsonPath('unread_by_category.kabar', 0);
    }

    public function test_donation_and_campaign_update_automatically_create_notifications(): void
    {
        $campaign = Campaign::where('status', 'active')->firstOrFail();

        // 1. Donor creates donation -> pending status notification created
        Sanctum::actingAs($this->asya);

        $createRes = $this->postJson('/api/donations', [
            'campaign_id' => $campaign->campaign_id,
            'amount' => 75000,
            'payment_method' => 'QRIS',
            'donor_message' => 'Semoga membantu!',
        ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.notification.category', 'status')
            ->assertJsonPath('data.notification.status', 'pending');

        $donationId = $createRes->json('data.donation.donation_id');

        // Donor cannot self-mark as paid (authorization check)
        $this->patchJson("/api/donations/{$donationId}/status", ['status' => 'paid'])
            ->assertStatus(403);

        // 2. Admin confirms payment -> status (success) + riwayat notifications created
        Sanctum::actingAs($this->operator);

        $paidRes = $this->patchJson("/api/donations/{$donationId}/status", ['status' => 'paid']);
        $paidRes->assertStatus(200);
        $this->assertCount(2, $paidRes->json('data.notifications'));

        // Donor cannot publish campaign update (authorization check)
        Sanctum::actingAs($this->asya);
        $this->postJson("/api/campaigns/{$campaign->campaign_id}/updates", [
            'update_type' => 'kabar_terbaru',
            'title' => 'Unauthorized',
            'summary' => 'Should fail',
            'detail_story' => 'Should fail',
        ])->assertStatus(403);

        // 3. Operator/Admin publishes campaign update -> kabar notification sent to donors
        Sanctum::actingAs($this->operator);
        $updateRes = $this->postJson("/api/campaigns/{$campaign->campaign_id}/updates", [
            'update_type' => 'kabar_terbaru',
            'title' => 'Penyaluran Logistik Tahap 1',
            'summary' => 'Paket sembako sudah dikirim ke lokasi bencana.',
            'detail_story' => 'Sebanyak 200 paket sembako telah diterima warga terdampak.',
        ]);

        $updateRes->assertStatus(201);
        $this->assertGreaterThanOrEqual(1, $updateRes->json('notified_donors_count'));

        // Verify Asya receives the new kabar notification
        Sanctum::actingAs($this->asya);
        $kabarList = $this->getJson('/api/notifications?category=kabar&search=Penyaluran%20Logistik');
        $kabarList->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.judul', 'Penyaluran Logistik Tahap 1');
    }
}
