<?php

namespace Tests\Feature;

use App\Models\Campaign;
use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class OperatorF009Test extends TestCase
{
    private User $operator;
    private User $otherOperator;
    private Category $category;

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

        $this->category = Category::create([
            'category_name' => 'Bencana Alam',
            'description' => 'Bantuan darurat',
            'is_active' => true,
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

        Schema::create('campaign_status_logs', function (Blueprint $table) {
            $table->bigIncrements('log_id');
            $table->unsignedBigInteger('campaign_id');
            $table->unsignedBigInteger('changed_by');
            $table->string('old_status', 30)->nullable();
            $table->string('new_status', 30);
            $table->text('reason')->nullable();
            $table->timestamp('changed_at')->useCurrent();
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

    public function test_operator_can_create_view_detail_and_update_own_campaign(): void
    {
        $this->actingAs($this->operator);

        $this->get(route('operator.buat-kampanye'))->assertOk();

        $createRes = $this->post(route('operator.kampanye.store'), [
            'title' => 'Bantuan Pendidikan Anak Pulau',
            'category_id' => $this->category->category_id,
            'description' => 'Penggalangan dana perlengkapan sekolah dan buku untuk anak-anak pulau terpencil.',
            'target_amount' => 25000000,
            'start_date' => now()->toDateString(),
            'end_date' => now()->addDays(30)->toDateString(),
            'status' => 'pending',
        ]);

        $campaign = Campaign::where('title', 'Bantuan Pendidikan Anak Pulau')->firstOrFail();
        $createRes->assertRedirect(route('operator.detail-kampanye', $campaign->campaign_id));
        $this->assertSame((int) $this->operator->user_id, (int) $campaign->operator_id);
        $this->assertSame('pending', $campaign->status);
        $this->assertDatabaseHas('campaign_status_logs', [
            'campaign_id' => $campaign->campaign_id,
            'new_status' => 'pending',
        ]);

        // List & Detail
        $this->get(route('operator.manajemen-kampanye'))->assertOk()->assertSee('Bantuan Pendidikan Anak Pulau');
        $this->get(route('operator.detail-kampanye', $campaign->campaign_id))->assertOk()->assertSee('Bantuan Pendidikan Anak Pulau');

        // Edit & Update
        $this->get(route('operator.kampanye.edit', $campaign->campaign_id))->assertOk();
        $updateRes = $this->put(route('operator.kampanye.update', $campaign->campaign_id), [
            'title' => 'Bantuan Pendidikan Anak Pulau Diperbarui',
            'category_id' => $this->category->category_id,
            'description' => 'Deskripsi terbaru penggalangan dana pendidikan untuk anak-anak di wilayah pesisir.',
            'target_amount' => 30000000,
            'start_date' => now()->toDateString(),
            'end_date' => now()->addDays(45)->toDateString(),
            'status' => 'draft',
            'status_reason' => 'Revisi deskripsi terlebih dahulu',
        ]);

        $updateRes->assertRedirect(route('operator.detail-kampanye', $campaign->campaign_id));
        $this->assertSame('Bantuan Pendidikan Anak Pulau Diperbarui', $campaign->fresh()->title);
        $this->assertSame('draft', $campaign->fresh()->status);

        // Operator cannot bypass admin approval directly to 'active'
        $this->put(route('operator.kampanye.update', $campaign->campaign_id), [
            'title' => 'Bantuan Pendidikan Anak Pulau Diperbarui',
            'category_id' => $this->category->category_id,
            'description' => 'Deskripsi terbaru penggalangan dana pendidikan untuk anak-anak di wilayah pesisir.',
            'target_amount' => 30000000,
            'start_date' => now()->toDateString(),
            'status' => 'active',
        ])->assertSessionHasErrors('status');
    }

    public function test_operator_cannot_view_or_edit_other_operators_campaign(): void
    {
        $otherCampaign = Campaign::create([
            'category_id' => $this->category->category_id,
            'operator_id' => $this->otherOperator->user_id,
            'title' => 'Kampanye Pihak Lain',
            'slug' => 'kampanye-pihak-lain',
            'description' => 'Deskripsi kampanye milik operator lain yang terpisah.',
            'target_amount' => 15000000,
            'start_date' => now()->toDateString(),
            'status' => 'active',
        ]);

        $this->actingAs($this->operator);
        $this->get(route('operator.detail-kampanye', $otherCampaign->campaign_id))->assertForbidden();
        $this->get(route('operator.kampanye.edit', $otherCampaign->campaign_id))->assertForbidden();
        $this->put(route('operator.kampanye.update', $otherCampaign->campaign_id), [
            'title' => 'Dibajak',
            'category_id' => $this->category->category_id,
            'description' => 'Percobaan ubah milik orang lain tidak boleh diizinkan.',
            'target_amount' => 15000000,
            'start_date' => now()->toDateString(),
            'status' => 'completed',
        ])->assertForbidden();
    }

    public function test_operator_can_list_create_and_update_categories(): void
    {
        $this->actingAs($this->operator);

        $this->get(route('operator.kategori.index'))->assertOk()->assertSee('Bencana Alam');

        $this->post(route('operator.kategori.store'), [
            'category_name' => 'Kesehatan Ibu & Anak',
            'description' => 'Program kesehatan ibu dan anak.',
            'is_active' => 1,
        ])->assertRedirect(route('operator.kategori.index'));

        $created = Category::where('category_name', 'Kesehatan Ibu & Anak')->firstOrFail();
        $this->assertTrue($created->is_active);

        $this->put(route('operator.kategori.update', $created->category_id), [
            'category_name' => 'Kesehatan Ibu dan Anak',
            'description' => 'Deskripsi diperbarui',
            'is_active' => 0,
        ])->assertRedirect(route('operator.kategori.index'));

        $this->assertSame('Kesehatan Ibu dan Anak', $created->fresh()->category_name);
        $this->assertFalse($created->fresh()->is_active);
    }
}
