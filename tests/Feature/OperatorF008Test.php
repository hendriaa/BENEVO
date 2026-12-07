<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Category;
use App\Models\Donation;
use App\Models\FinancialRecord;
use App\Models\PaymentTransaction;
use App\Models\PayoutTransaction;
use App\Models\User;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class OperatorF008Test extends TestCase
{
    private User $operator;
    private User $otherOperator;
    private User $admin;
    private Category $category;
    private Campaign $activeCampaign;

    protected function setUp(): void
    {
        parent::setUp();

        Config::set('database.default', 'sqlite');
        Config::set('database.connections.sqlite.database', ':memory:');
        DB::purge('sqlite');

        $this->createSchema();

        $this->admin = User::create([
            'name' => 'Admin Benevo',
            'email' => 'admin@benevo.org',
            'password_hash' => Hash::make('Pass123!'),
            'role' => 'admin',
            'is_active' => true,
        ]);

        $this->operator = User::create([
            'name' => 'Operator Satu',
            'email' => 'operator1@benevo.org',
            'password_hash' => Hash::make('Pass123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->otherOperator = User::create([
            'name' => 'Operator Dua',
            'email' => 'operator2@benevo.org',
            'password_hash' => Hash::make('Pass123!'),
            'role' => 'operator',
            'is_active' => true,
        ]);

        $this->category = Category::create([
            'category_name' => 'Bencana Alam',
            'description' => 'Bantuan bencana',
            'is_active' => true,
        ]);

        $this->activeCampaign = Campaign::create([
            'category_id' => $this->category->category_id,
            'operator_id' => $this->operator->user_id,
            'title' => 'Bantu Banjir Nusantara',
            'slug' => 'bantu-banjir-nusantara',
            'description' => 'Bantuan darurat banjir.',
            'target_amount' => 10000000,
            'start_date' => now()->subDays(5)->toDateString(),
            'end_date' => now()->addDays(20)->toDateString(),
            'status' => Campaign::STATUS_ACTIVE,
        ]);

        $otherCampaign = Campaign::create([
            'category_id' => $this->category->category_id,
            'operator_id' => $this->otherOperator->user_id,
            'title' => 'Kampanye Operator Lain',
            'slug' => 'kampanye-operator-lain',
            'description' => 'Tidak boleh tercampur.',
            'target_amount' => 5000000,
            'start_date' => now()->subDays(2)->toDateString(),
            'end_date' => now()->addDays(10)->toDateString(),
            'status' => Campaign::STATUS_ACTIVE,
        ]);

        // Paid donation today
        $dPaid = Donation::create([
            'campaign_id' => $this->activeCampaign->campaign_id,
            'donor_name' => 'Budi Santoso',
            'amount' => 500000,
            'is_anonymous' => false,
            'status' => Donation::STATUS_PAID,
        ]);
        PaymentTransaction::create([
            'donation_id' => $dPaid->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => '#BNV-TEST-001',
            'payment_method' => 'QRIS',
            'amount' => 500000,
            'status' => PaymentTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);

        // Pending donation (must NOT count toward collected/pemasukan)
        $dPending = Donation::create([
            'campaign_id' => $this->activeCampaign->campaign_id,
            'donor_name' => 'Sari',
            'amount' => 250000,
            'is_anonymous' => true,
            'status' => Donation::STATUS_PENDING,
        ]);
        PaymentTransaction::create([
            'donation_id' => $dPending->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => '#BNV-TEST-002',
            'payment_method' => 'GoPay',
            'amount' => 250000,
            'status' => PaymentTransaction::STATUS_PENDING,
        ]);

        // Other operator's paid donation (must NOT leak into operator1 totals)
        Donation::create([
            'campaign_id' => $otherCampaign->campaign_id,
            'donor_name' => 'Donatur Lain',
            'amount' => 999000,
            'is_anonymous' => false,
            'status' => Donation::STATUS_PAID,
        ]);

        // Successful payout & expense
        $payout = PayoutTransaction::create([
            'campaign_id' => $this->activeCampaign->campaign_id,
            'created_by' => $this->operator->user_id,
            'provider' => 'Bank BCA',
            'external_transaction_id' => 'PD-TEST-001',
            'recipient_name' => 'Posko Banjir',
            'amount' => 150000,
            'description' => 'Logistik darurat',
            'status' => PayoutTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);
        FinancialRecord::create([
            'payment_id' => null,
            'payout_id' => $payout->payout_id,
            'transaction_type' => FinancialRecord::TYPE_EXPENSE,
            'amount' => 120000,
            'description' => 'Pembelian sembako',
            'transaction_date' => now(),
        ]);
    }

    private function createSchema(): void
    {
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

        Schema::create('payment_transactions', function (Blueprint $table) {
            $table->bigIncrements('payment_id');
            $table->unsignedBigInteger('donation_id');
            $table->string('provider', 100);
            $table->string('provider_transaction_id', 200)->nullable();
            $table->string('payment_method', 50);
            $table->decimal('amount', 15, 2);
            $table->string('status', 20)->default('pending');
            $table->string('payment_url', 500)->nullable();
            $table->dateTime('paid_at')->nullable();
            $table->timestamps();
        });

        Schema::create('payout_transactions', function (Blueprint $table) {
            $table->bigIncrements('payout_id');
            $table->unsignedBigInteger('campaign_id')->nullable();
            $table->unsignedBigInteger('created_by');
            $table->string('provider', 100);
            $table->string('external_transaction_id', 200)->nullable();
            $table->string('recipient_name', 150);
            $table->decimal('amount', 15, 2);
            $table->text('description')->nullable();
            $table->string('status', 20)->default('pending');
            $table->dateTime('paid_at')->nullable();
            $table->timestamps();
        });

        Schema::create('financial_records', function (Blueprint $table) {
            $table->bigIncrements('record_id');
            $table->unsignedBigInteger('payment_id')->nullable();
            $table->unsignedBigInteger('payout_id')->nullable();
            $table->string('transaction_type', 20);
            $table->decimal('amount', 15, 2);
            $table->text('description')->nullable();
            $table->dateTime('transaction_date');
            $table->timestamp('created_at')->useCurrent();
        });
    }

    public function test_operator_dashboard_shows_real_scoped_financial_metrics(): void
    {
        $response = $this->actingAs($this->operator)->get(route('operator.dashboard'));

        $response->assertOk();
        $response->assertSee('Operator Satu');
        $response->assertSee('Rp 500.000'); // Total pemasukan / Donasi hari ini
        $response->assertSee('Rp 350.000'); // Dana tersedia (500.000 - 150.000)
        $response->assertSee('Rp 150.000'); // Total pencairan sukses
        $response->assertSee('Rp 120.000'); // Total pengeluaran tercatat
        $response->assertSee('Bantu Banjir Nusantara');
        $response->assertDontSee('Kampanye Operator Lain');
        $response->assertDontSee('Donatur Lain');
    }

    public function test_operator_rekapitulasi_dana_supports_period_filter(): void
    {
        $response = $this->actingAs($this->operator)->get(route('operator.rekapitulasi-dana', ['period' => '30d']));

        $response->assertOk();
        $response->assertSee('Rekapitulasi Dana');
        $response->assertSee('Bantu Banjir Nusantara');
        $response->assertSee('Rp 500.000');
        $response->assertSee('Rp 350.000');
    }

    public function test_operator_pemasukan_dana_donasi_filters_and_masks_anonymous(): void
    {
        $response = $this->actingAs($this->operator)->get(route('operator.pemasukan-dana-donasi'));

        $response->assertOk();
        $response->assertSee('Budi Santoso');
        $response->assertSee('Orang Baik'); // is_anonymous = true masks 'Sari'
        $response->assertDontSee('>Sari<', false);
        $response->assertDontSee('Donatur Lain');

        $filtered = $this->actingAs($this->operator)->get(route('operator.pemasukan-dana-donasi', ['status' => 'paid']));
        $filtered->assertOk();
        $filtered->assertSee('#BNV-TEST-001');
        $filtered->assertDontSee('#BNV-TEST-002');
    }

    public function test_admin_cannot_access_operator_f008_routes(): void
    {
        $this->actingAs($this->admin);
        $this->get(route('operator.dashboard'))->assertForbidden();
        $this->get(route('operator.rekapitulasi-dana'))->assertForbidden();
        $this->get(route('operator.pemasukan-dana-donasi'))->assertForbidden();
    }
}
