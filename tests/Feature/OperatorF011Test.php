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

class OperatorF011Test extends TestCase
{
    private User $operator;
    private User $otherOperator;
    private Campaign $campaign;
    private PayoutTransaction $successPayout;
    private PayoutTransaction $pendingPayout;
    private Donation $pendingDonation;
    private PaymentTransaction $pendingPayment;

    protected function setUp(): void
    {
        parent::setUp();

        Config::set('database.default', 'sqlite');
        Config::set('database.connections.sqlite.database', ':memory:');
        DB::purge('sqlite');

        $this->createSchema();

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

        $cat = Category::create([
            'category_name' => 'Bencana Alam',
            'is_active' => true,
        ]);

        $this->campaign = Campaign::create([
            'category_id' => $cat->category_id,
            'operator_id' => $this->operator->user_id,
            'title' => 'Bantu Banjir Nusantara',
            'slug' => 'bantu-banjir-nusantara',
            'description' => 'Bantuan darurat untuk korban banjir.',
            'target_amount' => 10000000,
            'start_date' => now()->subDays(5)->toDateString(),
            'status' => Campaign::STATUS_ACTIVE,
        ]);

        $paidDonation = Donation::create([
            'campaign_id' => $this->campaign->campaign_id,
            'donor_name' => 'Donatur Sukses',
            'amount' => 1000000,
            'status' => Donation::STATUS_PAID,
        ]);
        PaymentTransaction::create([
            'donation_id' => $paidDonation->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => '#BNV-PAID-1',
            'payment_method' => 'QRIS',
            'amount' => 1000000,
            'status' => PaymentTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);

        $this->pendingDonation = Donation::create([
            'campaign_id' => $this->campaign->campaign_id,
            'donor_name' => 'Donatur Pending',
            'donor_email' => 'pending@example.com',
            'amount' => 250000,
            'status' => Donation::STATUS_PENDING,
        ]);
        $this->pendingPayment = PaymentTransaction::create([
            'donation_id' => $this->pendingDonation->donation_id,
            'provider' => 'Midtrans',
            'provider_transaction_id' => '#BNV-PEND-2',
            'payment_method' => 'GoPay',
            'amount' => 250000,
            'status' => PaymentTransaction::STATUS_PENDING,
        ]);

        $this->successPayout = PayoutTransaction::create([
            'campaign_id' => $this->campaign->campaign_id,
            'created_by' => $this->operator->user_id,
            'provider' => 'Bank BCA',
            'external_transaction_id' => 'PD-SUC-001',
            'recipient_name' => 'Operator Satu',
            'amount' => 500000,
            'description' => 'Logistik',
            'status' => PayoutTransaction::STATUS_SUCCESS,
            'paid_at' => now(),
        ]);

        $this->pendingPayout = PayoutTransaction::create([
            'campaign_id' => $this->campaign->campaign_id,
            'created_by' => $this->operator->user_id,
            'provider' => 'Bank BCA',
            'external_transaction_id' => 'PD-PEN-002',
            'recipient_name' => 'Operator Satu',
            'amount' => 200000,
            'description' => 'Menunggu admin',
            'status' => PayoutTransaction::STATUS_PENDING,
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

        Schema::create('audit_logs', function (Blueprint $table) {
            $table->bigIncrements('audit_id');
            $table->unsignedBigInteger('user_id')->nullable();
            $table->string('action', 100);
            $table->string('entity_type', 100);
            $table->unsignedBigInteger('entity_id')->nullable();
            $table->longText('details')->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->timestamp('created_at')->useCurrent();
        });
    }

    public function test_operator_can_record_view_and_update_expenses_within_disbursed_limit(): void
    {
        $this->actingAs($this->operator);

        $this->get(route('operator.catatan-pengeluaran-donasi'))->assertOk();

        // Cannot record expense against a pending payout
        $this->post(route('operator.pengeluaran.store'), [
            'payout_id' => $this->pendingPayout->payout_id,
            'amount' => 50000,
            'description' => 'Tidak boleh untuk payout pending',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ])->assertSessionHasErrors('payout_id');

        // Cannot record expense exceeding 500.000 disbursed payout
        $this->post(route('operator.pengeluaran.store'), [
            'payout_id' => $this->successPayout->payout_id,
            'amount' => 600000,
            'description' => 'Melebihi pencairan',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ])->assertSessionHasErrors('amount');

        // Record valid 300.000 expense
        $storeRes = $this->post(route('operator.pengeluaran.store'), [
            'payout_id' => $this->successPayout->payout_id,
            'amount' => 300000,
            'description' => 'Pembelian 50 paket sembako',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ]);

        $record = FinancialRecord::where('transaction_type', FinancialRecord::TYPE_EXPENSE)->firstOrFail();
        $storeRes->assertRedirect(route('operator.pengeluaran.show', $record->record_id));
        $this->get(route('operator.pengeluaran.show', $record->record_id))
            ->assertOk()
            ->assertSee('Pembelian 50 paket sembako');

        // Update within 500.000 limit succeeds
        $this->put(route('operator.pengeluaran.update', $record->record_id), [
            'amount' => 450000,
            'description' => 'Pembelian 75 paket sembako',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ])->assertRedirect(route('operator.pengeluaran.show', $record->record_id));
        $this->assertEquals(450000.0, (float) $record->fresh()->amount);

        // Update exceeding 500.000 fails
        $this->put(route('operator.pengeluaran.update', $record->record_id), [
            'amount' => 550000,
            'description' => 'Melebihi batas',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ])->assertSessionHasErrors('amount');

        // Other operator cannot access or edit
        $this->actingAs($this->otherOperator);
        $this->get(route('operator.pengeluaran.show', $record->record_id))->assertForbidden();
        $this->put(route('operator.pengeluaran.update', $record->record_id), [
            'amount' => 100000,
            'description' => 'Dibajak',
            'transaction_date' => now()->format('Y-m-d\TH:i'),
        ])->assertForbidden();
    }

    public function test_operator_can_search_filter_view_and_confirm_pending_transactions_idempotently(): void
    {
        $this->actingAs($this->operator);

        // Search & Filter
        $this->get(route('operator.transaksi.index', ['q' => 'PEND-2', 'status' => 'pending']))
            ->assertOk()
            ->assertSee('#BNV-PEND-2')
            ->assertDontSee('#BNV-PAID-1');

        // Detail
        $this->get(route('operator.transaksi.show', $this->pendingDonation->donation_id))
            ->assertOk()
            ->assertSee('Donatur Pending');

        // Confirm pending -> paid (logs income in financial_records once)
        $this->patch(route('operator.transaksi.update-status', $this->pendingDonation->donation_id), [
            'status' => 'paid',
        ])->assertRedirect(route('operator.transaksi.show', $this->pendingDonation->donation_id));

        $this->assertSame('paid', $this->pendingDonation->fresh()->status);
        $this->assertSame('success', $this->pendingPayment->fresh()->status);
        $this->assertSame(1, FinancialRecord::where('payment_id', $this->pendingPayment->payment_id)->where('transaction_type', 'income')->count());

        // Attempt to update already-paid transaction again must fail (no double income!)
        $this->patch(route('operator.transaksi.update-status', $this->pendingDonation->donation_id), [
            'status' => 'paid',
        ])->assertSessionHasErrors('status');
        $this->assertSame(1, FinancialRecord::where('payment_id', $this->pendingPayment->payment_id)->where('transaction_type', 'income')->count());

        // Other operator cannot view or mutate
        $this->actingAs($this->otherOperator);
        $this->get(route('operator.transaksi.show', $this->pendingDonation->donation_id))->assertForbidden();
    }
}
