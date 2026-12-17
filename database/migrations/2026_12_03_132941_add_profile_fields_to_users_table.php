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
        Schema::table('users', function (Blueprint $table) {
            if (!Schema::hasColumn('users', 'nik')) {
                $table->string('nik', 20)->nullable()->after('phone');
            }
            if (!Schema::hasColumn('users', 'gender')) {
                $table->string('gender', 20)->nullable()->after('nik');
            }
            if (!Schema::hasColumn('users', 'birth_place')) {
                $table->string('birth_place', 100)->nullable()->after('gender');
            }
            if (!Schema::hasColumn('users', 'birth_date')) {
                $table->string('birth_date', 50)->nullable()->after('birth_place');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $columns = array_filter(
                ['nik', 'gender', 'birth_place', 'birth_date'],
                fn (string $column) => Schema::hasColumn('users', $column)
            );
            if (!empty($columns)) {
                $table->dropColumn($columns);
            }
        });
    }
};
