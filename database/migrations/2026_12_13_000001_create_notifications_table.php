<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('notifications')) {
            Schema::create('notifications', function (Blueprint $table) {
                $table->id('notification_id');
                $table->unsignedBigInteger('user_id');
                $table->unsignedBigInteger('related_campaign_id')->nullable();
                $table->unsignedBigInteger('related_donation_id')->nullable();
                $table->unsignedBigInteger('related_payout_id')->nullable();
                $table->string('title', 200);
                $table->text('message');
                $table->string('notification_type', 60);
                $table->boolean('is_read')->default(false);
                $table->timestamp('read_at')->nullable();
                $table->timestamp('created_at')->useCurrent();

                $table->index(['user_id', 'is_read'], 'idx_notifications_user_read');
                $table->index('related_campaign_id', 'idx_notifications_campaign');
                $table->index('related_donation_id', 'idx_notifications_donation');
                $table->index('related_payout_id', 'idx_notifications_payout');

                $table->foreign('user_id', 'fk_notifications_user')
                    ->references('user_id')->on('users')
                    ->onDelete('cascade')->onUpdate('cascade');
                $table->foreign('related_campaign_id', 'fk_notifications_campaign')
                    ->references('campaign_id')->on('campaigns')
                    ->onDelete('set null')->onUpdate('cascade');
                $table->foreign('related_donation_id', 'fk_notifications_donation')
                    ->references('donation_id')->on('donations')
                    ->onDelete('set null')->onUpdate('cascade');
                $table->foreign('related_payout_id', 'fk_notifications_payout')
                    ->references('payout_id')->on('payout_transactions')
                    ->onDelete('set null')->onUpdate('cascade');
            });
        } elseif (!Schema::hasColumn('notifications', 'related_payout_id')) {
            Schema::table('notifications', function (Blueprint $table) {
                $table->unsignedBigInteger('related_payout_id')->nullable()->after('related_donation_id');
                $table->index('related_payout_id', 'idx_notifications_payout');
            });
        }
    }

    public function down(): void
    {
        // Non-destructive: tidak menghapus tabel/kolom yang mungkin sudah berisi data.
    }
};
