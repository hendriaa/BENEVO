<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() === 'mysql') {
            DB::statement("ALTER TABLE `campaigns` MODIFY COLUMN `status` ENUM('draft','pending','active','completed','rejected','cancelled','frozen') NOT NULL DEFAULT 'draft'");
        }

        if (!Schema::hasTable('campaign_details')) {
            Schema::create('campaign_details', function (Blueprint $table) {
                $table->id('detail_id');
                $table->unsignedBigInteger('campaign_id')->unique();
                $table->boolean('is_medical')->default(false);
                $table->string('location', 255)->nullable();
                $table->string('beneficiary_name', 200)->nullable();
                $table->string('bank_name', 100)->nullable();
                $table->string('account_number', 100)->nullable();
                $table->string('account_holder_name', 150)->nullable();
                $table->string('patient_name', 150)->nullable();
                $table->string('patient_type', 60)->nullable();
                $table->string('hospital_name', 200)->nullable();
                $table->text('diagnosis')->nullable();
                $table->timestamps();

                $table->foreign('campaign_id', 'fk_campaign_detail_campaign')
                    ->references('campaign_id')->on('campaigns')
                    ->onDelete('cascade')->onUpdate('cascade');
            });
        }

        if (!Schema::hasTable('campaign_budget_plans')) {
            Schema::create('campaign_budget_plans', function (Blueprint $table) {
                $table->id('plan_id');
                $table->unsignedBigInteger('campaign_id');
                $table->string('item_title', 200);
                $table->decimal('amount', 15, 2);
                $table->timestamp('created_at')->useCurrent();

                $table->index('campaign_id', 'idx_budget_plan_campaign');
                $table->foreign('campaign_id', 'fk_budget_plan_campaign')
                    ->references('campaign_id')->on('campaigns')
                    ->onDelete('cascade')->onUpdate('cascade');
            });
        }

        if (!Schema::hasTable('campaign_documents')) {
            Schema::create('campaign_documents', function (Blueprint $table) {
                $table->id('document_id');
                $table->unsignedBigInteger('campaign_id');
                $table->string('document_role', 50)->default('supporting');
                $table->string('file_name', 255);
                $table->string('file_path', 500);
                $table->string('file_type', 20);
                $table->unsignedBigInteger('file_size_bytes')->default(0);
                $table->timestamp('created_at')->useCurrent();

                $table->index('campaign_id', 'idx_campaign_doc_campaign');
                $table->foreign('campaign_id', 'fk_campaign_doc_campaign')
                    ->references('campaign_id')->on('campaigns')
                    ->onDelete('cascade')->onUpdate('cascade');
            });
        }

        Schema::table('payout_transactions', function (Blueprint $table) {
            if (!Schema::hasColumn('payout_transactions', 'account_number')) {
                $table->string('account_number', 100)->nullable()->after('recipient_name');
            }
            if (!Schema::hasColumn('payout_transactions', 'purpose')) {
                $table->text('purpose')->nullable()->after('description');
            }
            if (!Schema::hasColumn('payout_transactions', 'update_news')) {
                $table->text('update_news')->nullable()->after('purpose');
            }
            if (!Schema::hasColumn('payout_transactions', 'rejection_reason')) {
                $table->text('rejection_reason')->nullable()->after('status');
            }
        });

        if (!Schema::hasTable('payout_documents')) {
            Schema::create('payout_documents', function (Blueprint $table) {
                $table->id('document_id');
                $table->unsignedBigInteger('payout_id');
                $table->string('file_name', 255);
                $table->string('file_path', 500);
                $table->string('file_type', 20);
                $table->unsignedBigInteger('file_size_bytes')->default(0);
                $table->timestamp('created_at')->useCurrent();

                $table->index('payout_id', 'idx_payout_doc_payout');
                $table->foreign('payout_id', 'fk_payout_doc_payout')
                    ->references('payout_id')->on('payout_transactions')
                    ->onDelete('cascade')->onUpdate('cascade');
            });
        }
    }

    public function down(): void
    {
        // Non-destructive
    }
};
