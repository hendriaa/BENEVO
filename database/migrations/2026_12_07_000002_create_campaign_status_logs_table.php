<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (!Schema::hasTable('campaign_status_logs')) {
            Schema::create('campaign_status_logs', function (Blueprint $table) {
                $table->bigIncrements('log_id');
                $table->unsignedBigInteger('campaign_id');
                $table->unsignedBigInteger('changed_by');
                $table->string('old_status', 30)->nullable();
                $table->string('new_status', 30);
                $table->text('reason')->nullable();
                $table->timestamp('changed_at')->useCurrent();

                $table->index('campaign_id');
                $table->index('changed_by');

                if (Schema::hasTable('campaigns')) {
                    $table->foreign('campaign_id')
                        ->references('campaign_id')
                        ->on('campaigns')
                        ->onUpdate('cascade')
                        ->onDelete('cascade');
                }

                if (Schema::hasTable('users')) {
                    $table->foreign('changed_by')
                        ->references('user_id')
                        ->on('users')
                        ->onUpdate('cascade')
                        ->onDelete('no action');
                }
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Non-destructive: do not drop logs automatically
    }
};
