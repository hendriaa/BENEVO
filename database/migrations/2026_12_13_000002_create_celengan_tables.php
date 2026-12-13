<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('celengan_wallets')) {
            Schema::create('celengan_wallets', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('user_id')->unique();
                $table->decimal('balance', 15, 2)->default(0);
                $table->timestamps();

                $table->foreign('user_id', 'fk_celengan_wallet_user')
                    ->references('user_id')->on('users')
                    ->onDelete('cascade')->onUpdate('cascade');
            });
        }

        if (!Schema::hasTable('celengan_transactions')) {
            Schema::create('celengan_transactions', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('wallet_id');
                $table->unsignedBigInteger('donation_id')->nullable();
                $table->string('type', 30);
                $table->decimal('amount', 15, 2);
                $table->text('description')->nullable();
                $table->timestamp('created_at')->useCurrent();

                $table->foreign('wallet_id', 'fk_celengan_tx_wallet')
                    ->references('id')->on('celengan_wallets')
                    ->onDelete('cascade')->onUpdate('cascade');
                $table->foreign('donation_id', 'fk_celengan_tx_donation')
                    ->references('donation_id')->on('donations')
                    ->onDelete('set null')->onUpdate('cascade');
            });
        }
    }

    public function down(): void
    {
        // Non-destructive
    }
};
