<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\AuthController;

// Login & logout (khusus Admin)
Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
Route::post('/login', [AuthController::class, 'login'])->name('login.process');
Route::match(['get', 'post'], '/logout', [AuthController::class, 'logout'])->name('logout');

// Harus login (Admin)
Route::middleware(['auth', 'role:admin'])->group(function () {
    Route::get('/', fn () => redirect()->route('dashboard'))->name('beranda');

    Route::get('/dashboard', [AdminController::class, 'dashboard'])->name('dashboard');
    Route::get('/rekapitulasi-dana', [AdminController::class, 'rekapitulasiDana'])->name('rekapitulasi-dana');
    Route::get('/peninjauan-pencairan-dana', [AdminController::class, 'peninjauanPencairanDana'])->name('peninjauan-pencairan-dana');
    Route::post('/peninjauan-pencairan-dana/{id}/setujui', [AdminController::class, 'setujuiPencairan'])->name('admin.pencairan.setujui');
    Route::post('/peninjauan-pencairan-dana/{id}/tolak', [AdminController::class, 'tolakPencairan'])->name('admin.pencairan.tolak');
    Route::get('/manajemen-kampanye', [AdminController::class, 'manajemenKampanye'])->name('manajemen-kampanye');
    Route::get('/donatur', [AdminController::class, 'donatur'])->name('donatur');

    // Kelola Akun Operator & Pendaftaran Operator
    Route::get('/kelola-akun-operator', [AdminController::class, 'kelolaAkunOperator'])->name('kelola-akun-operator');
    Route::put('/kelola-akun-operator/{id}', [AdminController::class, 'updateOperator'])->name('admin.operator.update');
    Route::post('/kelola-akun-operator/{id}/aktifkan', [AdminController::class, 'aktifkanOperator'])->name('admin.operator.aktifkan');
    Route::get('/pendaftaran-operator', [AdminController::class, 'pendaftaranOperator'])->name('pendaftaran-operator');
    Route::get('/detail-pendaftaran-operator', [AdminController::class, 'detailPendaftaranOperator'])->name('detail-pendaftaran-operator');
    Route::post('/pendaftaran-operator/{id}/setujui', [AdminController::class, 'setujuiPendaftaranOperator'])->name('admin.pendaftaran.setujui');
    Route::post('/pendaftaran-operator/{id}/tolak', [AdminController::class, 'tolakPendaftaranOperator'])->name('admin.pendaftaran.tolak');

    Route::get('/pengajuan-kampanye', [AdminController::class, 'pengajuanKampanye'])->name('pengajuan-kampanye');
    Route::get('/detail-pengajuan-kampanye', fn () => view('detail-pengajuan-kampanye'))->name('detail-pengajuan-kampanye');
    Route::get('/detail-pengajuan-kampanye-medis', fn () => view('detail-pengajuan-kampanye-medis'))->name('detail-pengajuan-kampanye-medis');
    Route::post('/pengajuan-kampanye/{id}/setujui', [AdminController::class, 'setujuiPengajuanKampanye'])->name('admin.pengajuan.setujui');
    Route::post('/pengajuan-kampanye/{id}/tolak', [AdminController::class, 'tolakPengajuanKampanye'])->name('admin.pengajuan.tolak');
    Route::get('/tangguhkan-operator', [AdminController::class, 'tangguhkanOperatorView'])->name('tangguhkan-operator');
    Route::post('/tangguhkan-operator/{id}', [AdminController::class, 'tangguhkanOperator'])->name('admin.operator.tangguhkan');
    Route::get('/operator-refund', [AdminController::class, 'operatorRefund'])->name('operator-refund');
    Route::get('/kampanye-ditinjau', [AdminController::class, 'kampanyeDitinjau'])->name('kampanye-ditinjau');
    Route::get('/detail-peninjauan-kampanye', [AdminController::class, 'detailPeninjauanKampanye'])->name('detail-peninjauan-kampanye');
    Route::post('/kampanye/{id}/bekukan', [AdminController::class, 'bekukanKampanye'])->name('admin.kampanye.bekukan');
    Route::get('/buat-kampanye', fn () => view('buat-kampanye'))->name('buat-kampanye');
    Route::get('/catatan-pengeluaran-donasi', fn () => view('catatan-pengeluaran-donasi'))->name('catatan-pengeluaran-donasi');
});
