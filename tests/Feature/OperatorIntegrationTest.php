<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Category;
use App\Models\Donation;
use App\Models\FinancialRecord;
use App\Models\Notification;
use App\Models\PaymentTransaction;
use App\Models\PayoutTransaction;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class OperatorIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    private User $operatorA;
    private User $operatorB;
    private User $donorUser;
    private Category $category;

    protected function setUp(): void
    {
        parent::setUp();

        $this->operatorA = User::create([
            'name' => 'Operator Alpha',
            'email' => 'operator.a.test@benevo.test',
            'phone' => '081111111111',
            'password_hash' => Hash::make('Operator123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->operatorB = User::create([
            'name' => 'Operator Beta',
            'email' => 'operator.b.test@benevo.test',
            'phone' => '082222222222',
            'password_hash' => Hash::make('Operator123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->donorUser = User::create([
            'name' => 'Donatur Biasa',
            'email' => 'donor.test@benevo.test',
            'phone' => '083333333333',
            'password_hash' => Hash::make('Donor123!'),
            'role' => 'donatur',
            'is_active' => true,
        ]);

        $this->category = Category::firstOrCreate(
            ['category_name' => 'Bencana Alam'],
            ['description' => 'Bencana alam', 'is_active' => true]
        );
    }

    public function test_non_operator_cannot_access_operator_endpoints(): void
    {
        $token = $this->donorUser->createToken('donor-test')->plainTextToken;

        $this->withToken($token)->getJson('/api/operator/dashboard')->assertStatus(403);
        $this->withToken($token)->getJson('/api/operator/campaigns')->assertStatus(403);
        $this->withToken($token)->getJson('/api/operator/incomes')->assertStatus(403);
        $this->withToken($token)->getJson('/api/operator/payouts')->assertStatus(403);
        $this->withToken($token)->getJson('/api/operator/expenses')->assertStatus(403);
        $this->withToken($token)->getJson('/api/operator/notifications')->assertStatus(403);
    }

    public function test_operator_cannot_access_other_operators_campaign_or_payout(): void
    {
        $campaignB = Campaign::create([
            'category_id' => $this->category->category_id,
            'operator_id' => $this->operatorB->user_id,
            'title' => 'Kampanye Milik Operator Beta',
            'slug' => 'kampanye-operator-beta-' . uniqid(),
            'description' => 'Deskripsi kampanye B',
            'target_amount' => 10000000,
            'start_date' => now()->toDateString(),
            'end_date' => now()->addDays(10)->toDateString(),
            'status' => 'active',
        ]);

        $tokenA = $this->operatorA->createToken('op-a')->plainTextToken;

        $this->withToken($tokenA)->getJson("/api/operator/campaigns/{$campaignB->campaign_id}")->assertStatus(403);
        $this->withToken($tokenA)->patchJson("/api/operator/campaigns/{$campaignB->campaign_id}", [
            'description' => 'Mencoba mengubah milik orang lain',
        ])->assertStatus(403);

        $this->withToken($tokenA)->postJson('/api/operator/payouts', [
            'campaign_id' => $campaignB->campaign_id,
            'amount' => 50000,
            'bank_name' => 'Bank - BCA(VA)',
            'account_number' => '1234567890',
            'owner_name' => 'Operator Alpha',
            'purpose' => 'Unauthorized',
            'update_news' => 'Unauthorized',
        ])->assertStatus(403);
    }

    public function test_campaign_submission_with_uploads_and_dashboard_stats(): void
    {
        Storage::fake('public');
        $tokenA = $this->operatorA->createToken('op-a')->plainTextToken;

        $thumbnail = UploadedFile::fake()->create('thumb.jpg', 50, 'image/jpeg');
        $doc = UploadedFile::fake()->create('proposal.pdf', 120, 'application/pdf');

        $createRes = $this->withToken($tokenA)->post('/api/operator/campaigns', [
            'category_id' => $this->category->category_id,
            'title' => 'Bantuan Darurat Banjir Test Integrasi',
            'description' => 'Narasi lengkap penggalangan dana darurat banjir.',
            'target_amount' => 5000000,
            'start_date' => now()->toDateString(),
            'end_date' => now()->addDays(14)->toDateString(),
            'location' => 'Bandung, Jawa Barat',
            'beneficiary_name' => 'Warga Terdampak',
            'is_medical' => '0',
            'expense_plans' => json_encode([
                ['title' => 'Sembako', 'amount' => 3000000],
                ['title' => 'Air Bersih', 'amount' => 2000000],
            ]),
            'thumbnail' => $thumbnail,
            'documents' => [$doc],
        ], ['Accept' => 'application/json']);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.title', 'Bantuan Darurat Banjir Test Integrasi');

        $campaignId = $createRes->json('data.campaign_id');

        $this->assertDatabaseHas('campaign_details', [
            'campaign_id' => $campaignId,
            'location' => 'Bandung, Jawa Barat',
        ]);
        $this->assertDatabaseCount('campaign_budget_plans', 2);
        $this->assertDatabaseHas('campaign_documents', [
            'campaign_id' => $campaignId,
            'document_role' => 'supporting',
            'file_name' => 'proposal.pdf',
        ]);

        // Aktifkan kampanye dan tambahkan donasi paid agar muncul di dashboard & income
        Campaign::where('campaign_id', $campaignId)->update(['status' => 'active']);

        $paidDonation = Donation::create([
            'campaign_id' => $campaignId,
            'donor_id' => $this->donorUser->user_id,
            'donor_name' => 'Donatur Rahasia',
            'donor_email' => $this->donorUser->email,
            'amount' => 5000000,
            'is_anonymous' => true,
            'status' => Donation::STATUS_PAID,
        ]);
        PaymentTransaction::create([
            'donation_id' => $paidDonation->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => 'TX-PAID-' . uniqid(),
            'payment_method' => 'QRIS',
            'amount' => 5000000,
            'status' => PaymentTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);

        $failedDonation = Donation::create([
            'campaign_id' => $campaignId,
            'donor_id' => $this->donorUser->user_id,
            'donor_name' => 'Donatur Gagal',
            'donor_email' => $this->donorUser->email,
            'amount' => 250000,
            'is_anonymous' => false,
            'status' => Donation::STATUS_FAILED,
        ]);
        PaymentTransaction::create([
            'donation_id' => $failedDonation->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => 'TX-FAIL-' . uniqid(),
            'payment_method' => 'BCA (VA)',
            'amount' => 250000,
            'status' => PaymentTransaction::STATUS_FAILED,
        ]);

        $dashRes = $this->withToken($tokenA)->getJson('/api/operator/dashboard');
        $dashRes->assertStatus(200)
            ->assertJsonPath('data.operator.email', $this->operatorA->email)
            ->assertJsonPath('data.active_campaigns_count', 1)
            ->assertJsonPath('data.total_collected_amount', 5000000)
            ->assertJsonCount(7, 'data.weekly_activity');

        $incomeRes = $this->withToken($tokenA)->getJson('/api/operator/incomes');
        $incomeRes->assertStatus(200)
            ->assertJsonPath('summary.success_count', 1)
            ->assertJsonPath('summary.failed_count', 1);

        $paidRow = collect($incomeRes->json('data'))->firstWhere('donation_id', $paidDonation->donation_id);
        $this->assertSame('Hamba Allah', $paidRow['donor_name']);
        $this->assertTrue($paidRow['is_success']);
    }

    public function test_payout_validation_expenses_and_notifications(): void
    {
        $campaign = Campaign::create([
            'category_id' => $this->category->category_id,
            'operator_id' => $this->operatorA->user_id,
            'title' => 'Kampanye Siap Cair Test',
            'slug' => 'kampanye-siap-cair-' . uniqid(),
            'description' => 'Kampanye sudah memenuhi target.',
            'target_amount' => 1000000,
            'start_date' => now()->subDays(5)->toDateString(),
            'end_date' => now()->addDays(5)->toDateString(),
            'status' => 'active',
        ]);

        $donation = Donation::create([
            'campaign_id' => $campaign->campaign_id,
            'donor_id' => $this->donorUser->user_id,
            'donor_name' => 'Donatur Baik',
            'amount' => 1000000,
            'is_anonymous' => false,
            'status' => Donation::STATUS_PAID,
        ]);
        PaymentTransaction::create([
            'donation_id' => $donation->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => 'TX-PAYOUT-' . uniqid(),
            'payment_method' => 'QRIS',
            'amount' => 1000000,
            'status' => PaymentTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);

        $tokenA = $this->operatorA->createToken('op-a')->plainTextToken;

        // Coba cairkan melebihi saldo tersedia -> ditolak 422
        $this->withToken($tokenA)->postJson('/api/operator/payouts', [
            'campaign_id' => $campaign->campaign_id,
            'amount' => 2000000,
            'bank_name' => 'Bank - BCA(VA)',
            'account_number' => '1234567890',
            'owner_name' => 'Operator Alpha',
            'purpose' => 'Pembelian logistik',
            'update_news' => 'Pencairan tahap 1',
        ])->assertStatus(422);

        // Cairkan Rp 600.000 -> berhasil dibuat berstatus pending (bukan success)
        $payoutRes = $this->withToken($tokenA)->postJson('/api/operator/payouts', [
            'campaign_id' => $campaign->campaign_id,
            'amount' => 600000,
            'bank_name' => 'Bank - BCA(VA)',
            'account_number' => '1234567890',
            'owner_name' => 'Operator Alpha',
            'purpose' => 'Pembelian logistik',
            'update_news' => 'Pencairan tahap 1',
        ]);
        $payoutRes->assertStatus(201)
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.amount', 600000);

        // Coba cairkan lagi Rp 500.000 (sisa hanya 400.000) -> ditolak 422
        $this->withToken($tokenA)->postJson('/api/operator/payouts', [
            'campaign_id' => $campaign->campaign_id,
            'amount' => 500000,
            'bank_name' => 'Bank - BCA(VA)',
            'account_number' => '1234567890',
            'owner_name' => 'Operator Alpha',
            'purpose' => 'Pembelian tambahan',
            'update_news' => 'Pencairan tahap 2',
        ])->assertStatus(422);

        // Pengeluaran pending tidak boleh dihitung sebagai realized expense
        $expensePending = $this->withToken($tokenA)->getJson('/api/operator/expenses');
        $expensePending->assertStatus(200)
            ->assertJsonPath('summary.total_realized_expense', 0)
            ->assertJsonPath('summary.total_pending_payout', 600000);

        // Simulasikan 1 payout disetujui dan tercatat sekali di financial_records
        $payoutId = $payoutRes->json('data.payout_id');
        PayoutTransaction::where('payout_id', $payoutId)->update([
            'status' => 'success',
            'paid_at' => now(),
        ]);
        FinancialRecord::create([
            'payment_id' => null,
            'payout_id' => $payoutId,
            'transaction_type' => FinancialRecord::TYPE_EXPENSE,
            'amount' => 600000,
            'description' => 'Realisasi pencairan tahap 1',
            'transaction_date' => now(),
        ]);

        $expenseSuccess = $this->withToken($tokenA)->getJson('/api/operator/expenses');
        $expenseSuccess->assertStatus(200)
            ->assertJsonPath('summary.total_realized_expense', 600000)
            ->assertJsonPath('summary.total_pending_payout', 0)
            ->assertJsonPath('data.0.status', 'disetujui')
            ->assertJsonPath('data.0.is_realized', true);

        // Cek notifikasi otomatis terbuat saat pengajuan pencairan dan bisa ditandai dibaca
        $notifList = $this->withToken($tokenA)->getJson('/api/operator/notifications');
        $notifList->assertStatus(200)
            ->assertJsonPath('unread_count', 1);

        $notifId = $notifList->json('data.0.notification_id');
        $this->withToken($tokenA)->patchJson("/api/operator/notifications/{$notifId}/read")
            ->assertStatus(200)
            ->assertJsonPath('unread_count', 0);

        // Operator B tidak boleh membaca/mengubah notifikasi Operator A
        $this->app['auth']->forgetGuards();
        $tokenB = $this->operatorB->createToken('op-b')->plainTextToken;
        $this->withToken($tokenB)->patchJson("/api/operator/notifications/{$notifId}/read")
            ->assertStatus(403);
    }
}
