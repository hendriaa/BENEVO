<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;

// Login (hanya untuk guest) & logout
Route::middleware(['guest', 'nocache'])->group(function () {
    Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AuthController::class, 'login'])->name('login.process');
});

Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

// Harus login (admin ATAU operator) + anti-cache riwayat browser
Route::middleware(['auth', 'nocache'])->group(function () {

    Route::get('/', function () {
        $role = auth()->user()?->role;

        if ($role === 'operator') {
            return redirect()->route('operator.dashboard');
        }

        if ($role === 'admin') {
            return redirect()->route('dashboard');
        }

        abort(403, 'Anda tidak punya akses ke halaman ini.');
    })->name('beranda');

    // ===== Halaman khusus ADMIN =====
    Route::middleware('role:admin')->group(function () {
        Route::get('/dashboard', fn () => view('dashboard'))->name('dashboard');
        Route::get('/kelola-akun-operator', fn () => view('kelola-akun-operator'))->name('kelola-akun-operator');
        Route::get('/pengajuan-kampanye', fn () => view('pengajuan-kampanye'))->name('pengajuan-kampanye');
        Route::get('/detail-pengajuan-kampanye', fn () => view('detail-pengajuan-kampanye'))->name('detail-pengajuan-kampanye');
    });

    // ===== Halaman khusus OPERATOR =====
    Route::middleware('role:operator')->group(function () {
        // F008: Dashboard, Rekapitulasi Dana, Pemantauan Pemasukan
        Route::get('/operator/dashboard', [\App\Http\Controllers\Operator\DashboardController::class, 'index'])->name('operator.dashboard');
        Route::get('/operator/rekapitulasi-dana', [\App\Http\Controllers\Operator\FinancialReportController::class, 'recap'])->name('operator.rekapitulasi-dana');
        Route::get('/operator/pemasukan-dana-donasi', [\App\Http\Controllers\Operator\FinancialReportController::class, 'income'])->name('operator.pemasukan-dana-donasi');

        // F009: Pengelolaan Kampanye & Kategori
        Route::get('/operator/manajemen-kampanye', [\App\Http\Controllers\Operator\CampaignController::class, 'index'])->name('operator.manajemen-kampanye');
        Route::get('/operator/buat-kampanye', [\App\Http\Controllers\Operator\CampaignController::class, 'create'])->name('operator.buat-kampanye');
        Route::post('/operator/kampanye', [\App\Http\Controllers\Operator\CampaignController::class, 'store'])->name('operator.kampanye.store');
        Route::get('/operator/kampanye/{campaign}', [\App\Http\Controllers\Operator\CampaignController::class, 'show'])->whereNumber('campaign')->name('operator.detail-kampanye');
        Route::get('/operator/kampanye/{campaign}/ubah', [\App\Http\Controllers\Operator\CampaignController::class, 'edit'])->whereNumber('campaign')->name('operator.kampanye.edit');
        Route::put('/operator/kampanye/{campaign}', [\App\Http\Controllers\Operator\CampaignController::class, 'update'])->whereNumber('campaign')->name('operator.kampanye.update');

        Route::get('/operator/kategori', [\App\Http\Controllers\Operator\CategoryController::class, 'index'])->name('operator.kategori.index');
        Route::post('/operator/kategori', [\App\Http\Controllers\Operator\CategoryController::class, 'store'])->name('operator.kategori.store');
        Route::put('/operator/kategori/{category}', [\App\Http\Controllers\Operator\CategoryController::class, 'update'])->whereNumber('category')->name('operator.kategori.update');

        // F010: Pengajuan Pencairan Dana
        Route::get('/operator/pencairan-dana', [\App\Http\Controllers\Operator\PayoutController::class, 'create'])->name('operator.pencairan-dana');
        Route::get('/operator/kampanye/{campaign}/pencairan', [\App\Http\Controllers\Operator\PayoutController::class, 'create'])->whereNumber('campaign')->name('operator.pencairan.create');
        Route::post('/operator/pencairan-dana', [\App\Http\Controllers\Operator\PayoutController::class, 'store'])->name('operator.pencairan.store');
        Route::get('/operator/status-pencairan', [\App\Http\Controllers\Operator\PayoutController::class, 'index'])->name('operator.status-pencairan');
        Route::get('/operator/status-pencairan/{payout}', [\App\Http\Controllers\Operator\PayoutController::class, 'show'])->whereNumber('payout')->name('operator.status-pencairan.show');

        // F011: Catatan Pengeluaran Dana & Pengelolaan Transaksi
        Route::get('/operator/catatan-pengeluaran-donasi', [\App\Http\Controllers\Operator\TransactionController::class, 'expenses'])->name('operator.catatan-pengeluaran-donasi');
        Route::post('/operator/pengeluaran', [\App\Http\Controllers\Operator\TransactionController::class, 'storeExpense'])->name('operator.pengeluaran.store');
        Route::get('/operator/pengeluaran/{record}', [\App\Http\Controllers\Operator\TransactionController::class, 'showExpense'])->whereNumber('record')->name('operator.pengeluaran.show');
        Route::put('/operator/pengeluaran/{record}', [\App\Http\Controllers\Operator\TransactionController::class, 'updateExpense'])->whereNumber('record')->name('operator.pengeluaran.update');

        Route::get('/operator/transaksi', [\App\Http\Controllers\Operator\TransactionController::class, 'transactions'])->name('operator.transaksi.index');
        Route::get('/operator/transaksi/{donation}', [\App\Http\Controllers\Operator\TransactionController::class, 'showTransaction'])->whereNumber('donation')->name('operator.transaksi.show');
        Route::patch('/operator/transaksi/{donation}/status', [\App\Http\Controllers\Operator\TransactionController::class, 'updateTransactionStatus'])->whereNumber('donation')->name('operator.transaksi.update-status');
    });

    // ===== Halaman yang boleh dibuka ADMIN dan OPERATOR =====
    Route::middleware('role:admin,operator')->group(function () {
        Route::get('/rekapitulasi-dana', fn () => view('rekapitulasi-dana'))->name('rekapitulasi-dana');
        Route::get('/manajemen-kampanye', fn () => view('manajemen-kampanye'))->name('manajemen-kampanye');
        Route::get('/donatur', fn () => view('donatur'))->name('donatur');
        Route::get('/buat-kampanye', fn () => view('buat-kampanye'))->name('buat-kampanye');
        Route::get('/catatan-pengeluaran-donasi', fn () => view('catatan-pengeluaran-donasi'))->name('catatan-pengeluaran-donasi');
    });
});
