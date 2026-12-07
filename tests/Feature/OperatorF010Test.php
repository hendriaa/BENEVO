<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\Campaign;
use App\Models\Category;
use App\Models\Donation;
use App\Models\PayoutTransaction;
use App\Models\User;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class OperatorF010Test extends TestCase
{
    private User $operator;
    private User $otherOperator;
    private Campaign $campaign;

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

        Donation::create([
            'campaign_id' => $this->campaign->campaign_id,
            'donor_name' => 'Donatur A',
            'amount' => 1000000,
            'status' => Donation::STATUS_PAID,
        ]);

        // Pending donation must NOT be withdrawable
        Donation::create([
            'campaign_id' => $this->campaign->campaign_id,
            'donor_name' => 'Donatur Pending',
            'amount' => 500000,
            'status' => Donation::STATUS_PENDING,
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

    public function test_operator_can_submit_payout_and_available_balance_prevents_overdraw_and_duplicates(): void
    {
        $this->actingAs($this->operator);

        $this->get(route('operator.pencairan-dana'))->assertOk()->assertSee('Rp 1.000.000');

        // Overdraw (> 1.000.000 paid) must be rejected
        $this->post(route('operator.pencairan.store'), [
            'campaign_id' => $this->campaign->campaign_id,
            'amount' => 1200000,
            'provider' => 'Bank BCA',
            'account_number' => '7012345678',
            'recipient_name' => 'Operator Satu',
            'purpose' => 'Pembelian logistik darurat',
            'agree_terms' => '1',
            'idempotency_token' => 'token-overdraw',
        ])->assertSessionHasErrors('amount');

        // Valid payout request (600.000) -> pending for Admin review
        $res = $this->post(route('operator.pencairan.store'), [
            'campaign_id' => $this->campaign->campaign_id,
            'amount' => 600000,
            'provider' => 'Bank BCA',
            'account_number' => '7012345678',
            'recipient_name' => 'Operator Satu',
            'purpose' => 'Pembelian logistik tahap 1',
            'agree_terms' => '1',
            'idempotency_token' => 'token-unique-1',
        ]);

        $payout = PayoutTransaction::firstOrFail();
        $res->assertRedirect(route('operator.status-pencairan.show', $payout->payout_id));
        $this->assertSame('pending', $payout->status);
        $this->assertNull($payout->paid_at);

        // Duplicate submit with same idempotency_token must be blocked
        $this->post(route('operator.pencairan.store'), [
            'campaign_id' => $this->campaign->campaign_id,
            'amount' => 200000,
            'provider' => 'Bank BCA',
            'account_number' => '7012345678',
            'recipient_name' => 'Operator Satu',
            'purpose' => 'Double click',
            'agree_terms' => '1',
            'idempotency_token' => 'token-unique-1',
        ])->assertRedirect(route('operator.status-pencairan'));
        $this->assertSame(1, PayoutTransaction::count());

        // Second request exceeding remaining 400.000 (1.000.000 - 600.000) must fail
        $this->post(route('operator.pencairan.store'), [
            'campaign_id' => $this->campaign->campaign_id,
            'amount' => 500000,
            'provider' => 'Bank BCA',
            'account_number' => '7012345678',
            'recipient_name' => 'Operator Satu',
            'purpose' => 'Tahap 2',
            'agree_terms' => '1',
            'idempotency_token' => 'token-unique-2',
        ])->assertSessionHasErrors('amount');
    }

    public function test_operator_can_view_payout_history_and_rejection_reason(): void
    {
        $rejected = PayoutTransaction::create([
            'campaign_id' => $this->campaign->campaign_id,
            'created_by' => $this->operator->user_id,
            'provider' => 'Bank Mandiri',
            'external_transaction_id' => 'PD-REJ-001',
            'recipient_name' => 'Operator Satu',
            'amount' => 200000,
            'description' => 'Pembelian tenda',
            'status' => PayoutTransaction::STATUS_FAILED,
        ]);

        AuditLog::create([
            'user_id' => $this->operator->user_id,
            'action' => 'PAYOUT_REJECTED',
            'entity_type' => 'payout_transaction',
            'entity_id' => $rejected->payout_id,
            'details' => ['rejection_reason' => 'Bukti RAB belum lengkap.'],
        ]);

        $this->actingAs($this->operator);
        $this->get(route('operator.status-pencairan'))
            ->assertOk()
            ->assertSee('PD-REJ-001')
            ->assertSee('Bukti RAB belum lengkap.');

        $this->get(route('operator.status-pencairan.show', $rejected->payout_id))
            ->assertOk()
            ->assertSee('Ditolak / Gagal')
            ->assertSee('Bukti RAB belum lengkap.');

        // Other operator cannot view this payout
        $this->actingAs($this->otherOperator)
            ->get(route('operator.status-pencairan.show', $rejected->payout_id))
            ->assertForbidden();
    }
}
