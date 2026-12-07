<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\AuthController;

// Login & logout
Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
Route::post('/login', [AuthController::class, 'login'])->name('login.process');
Route::match(['get', 'post'], '/logout', [AuthController::class, 'logout'])->name('logout');

// Harus login (admin ATAU operator)
Route::middleware('auth')->group(function () {

    Route::get('/', function () {
        return auth()->user()->role === 'operator'
            ? redirect()->route('operator.dashboard')
            : redirect()->route('dashboard');
    })->name('beranda');

    // ===== Halaman khusus ADMIN =====
    Route::middleware('role:admin')->group(function () {
        Route::get('/dashboard', [AdminController::class, 'dashboard'])->name('dashboard');
        Route::get('/rekapitulasi-dana', [AdminController::class, 'rekapitulasiDana'])->name('rekapitulasi-dana');
        Route::get('/peninjauan-pencairan-dana', [AdminController::class, 'peninjauanPencairanDana'])->name('peninjauan-pencairan-dana');
        Route::post('/peninjauan-pencairan-dana/{id}/setujui', [AdminController::class, 'setujuiPencairan'])->name('admin.pencairan.setujui');
        Route::post('/peninjauan-pencairan-dana/{id}/tolak', [AdminController::class, 'tolakPencairan'])->name('admin.pencairan.tolak');
        Route::get('/manajemen-kampanye', fn () => view('manajemen-kampanye'))->name('manajemen-kampanye');
        Route::get('/donatur', fn () => view('donatur'))->name('donatur');
        Route::get('/kelola-akun-operator', [AdminController::class, 'kelolaAkunOperator'])->name('kelola-akun-operator');
        Route::put('/kelola-akun-operator/{id}', [AdminController::class, 'updateOperator'])->name('admin.operator.update');
        Route::post('/kelola-akun-operator/{id}/aktifkan', [AdminController::class, 'aktifkanOperator'])->name('admin.operator.aktifkan');
        Route::get('/pengajuan-kampanye', fn () => view('pengajuan-kampanye'))->name('pengajuan-kampanye');
        Route::get('/detail-pengajuan-kampanye', fn () => view('detail-pengajuan-kampanye'))->name('detail-pengajuan-kampanye');
        Route::get('/tangguhkan-operator', [AdminController::class, 'tangguhkanOperatorView'])->name('tangguhkan-operator');
        Route::post('/tangguhkan-operator/{id}', [AdminController::class, 'tangguhkanOperator'])->name('admin.operator.tangguhkan');
        Route::get('/operator-refund', fn () => view('operator-refund'))->name('operator-refund');
        Route::get('/kampanye-ditinjau', [AdminController::class, 'kampanyeDitinjau'])->name('kampanye-ditinjau');
        Route::get('/detail-peninjauan-kampanye', [AdminController::class, 'detailPeninjauanKampanye'])->name('detail-peninjauan-kampanye');
        Route::post('/kampanye/{id}/bekukan', [AdminController::class, 'bekukanKampanye'])->name('admin.kampanye.bekukan');
    });

    // ===== Halaman khusus OPERATOR =====
    Route::middleware('role:operator')->group(function () {
        Route::get('/operator/dashboard', fn () => view('operator.dashboard'))->name('operator.dashboard');
        Route::get('/operator/manajemen-kampanye', fn () => view('operator.manajemen-kampanye'))->name('operator.manajemen-kampanye');
        Route::get('/operator/pemasukan-dana-donasi', fn () => view('operator.pemasukan-dana-donasi'))->name('operator.pemasukan-dana-donasi');
        Route::get('/operator/detail-kampanye', fn () => view('operator.detail-kampanye'))->name('operator.detail-kampanye');
        Route::get('/operator/pencairan-dana', fn () => view('operator.pencairan-dana'))->name('operator.pencairan-dana');
        Route::get('/operator/status-pencairan', fn () => view('operator.status-pencairan'))->name('operator.status-pencairan');
        Route::get('/operator/kampanye/buat/detail', [\App\Http\Controllers\OperatorCampaignWizardController::class, 'step2'])->name('operator.kampanye.create.step2');
        Route::post('/operator/kampanye/buat/detail', [\App\Http\Controllers\OperatorCampaignWizardController::class, 'storeStep2'])->name('operator.kampanye.store.step2');
        Route::get('/operator/kampanye/buat/dokumen', [\App\Http\Controllers\OperatorCampaignWizardController::class, 'step3'])->name('operator.kampanye.create.step3');
        Route::post('/operator/kampanye/buat/dokumen', [\App\Http\Controllers\OperatorCampaignWizardController::class, 'storeStep3'])->name('operator.kampanye.store.step3');
        Route::get('/operator/buat-kampanye', fn () => redirect()->route('buat-kampanye'))->name('operator.buat-kampanye');
        Route::get('/operator/catatan-pengeluaran-donasi', fn () => redirect()->route('catatan-pengeluaran-donasi'))->name('operator.catatan-pengeluaran-donasi');
        Route::get('/operator/rekapitulasi-dana', fn () => view('operator.rekapitulasi-dana'))->name('operator.rekapitulasi-dana');
    });

    // ===== Halaman yang boleh dibuka admin DAN operator =====
    Route::middleware('role:admin,operator')->group(function () {
        Route::get('/buat-kampanye', fn () => view('buat-kampanye'))->name('buat-kampanye');
        Route::get('/catatan-pengeluaran-donasi', fn () => view('catatan-pengeluaran-donasi'))->name('catatan-pengeluaran-donasi');
    });
});
