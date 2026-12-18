<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;

// Login & logout
Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
Route::post('/login', [AuthController::class, 'login'])->name('login.process');
Route::match(['get', 'post'], '/logout', [AuthController::class, 'logout'])->name('logout');

// Harus login (admin)
Route::middleware('auth')->group(function () {

    Route::get('/', function () {
        return redirect()->route('dashboard');
    })->name('beranda');

    // ===== Halaman khusus ADMIN =====
    Route::middleware('role:admin')->group(function () {
        Route::get('/dashboard', fn () => view('dashboard'))->name('dashboard');
        Route::get('/rekapitulasi-dana', fn () => view('rekapitulasi-dana'))->name('rekapitulasi-dana');
        Route::get('/peninjauan-pencairan-dana', fn () => view('peninjauan-pencairan-dana'))->name('peninjauan-pencairan-dana');
        Route::get('/manajemen-kampanye', fn () => view('manajemen-kampanye'))->name('manajemen-kampanye');
        Route::get('/donatur', fn () => view('donatur'))->name('donatur');
        Route::get('/kelola-akun-operator', fn () => view('kelola-akun-operator'))->name('kelola-akun-operator');
        Route::get('/pendaftaran-operator', fn () => view('pendaftaran-operator'))->name('pendaftaran-operator');
        Route::get('/detail-pendaftaran-operator', fn () => view('detail-pendaftaran-operator'))->name('detail-pendaftaran-operator');
        Route::get('/pengajuan-kampanye', fn () => view('pengajuan-kampanye'))->name('pengajuan-kampanye');
        Route::get('/detail-pengajuan-kampanye', fn () => view('detail-pengajuan-kampanye'))->name('detail-pengajuan-kampanye');
        Route::get('/detail-pengajuan-kampanye-medis', fn () => view('detail-pengajuan-kampanye-medis'))->name('detail-pengajuan-kampanye-medis');
        Route::get('/tangguhkan-operator', fn () => view('tangguhkan-operator'))->name('tangguhkan-operator');
        Route::get('/operator-refund', fn () => view('operator-refund'))->name('operator-refund');
        Route::get('/kampanye-ditinjau', fn () => view('kampanye-ditinjau'))->name('kampanye-ditinjau');
        Route::get('/detail-peninjauan-kampanye', fn () => view('detail-peninjauan-kampanye'))->name('detail-peninjauan-kampanye');
        Route::get('/buat-kampanye', fn () => view('buat-kampanye'))->name('buat-kampanye');
        Route::get('/catatan-pengeluaran-donasi', fn () => view('catatan-pengeluaran-donasi'))->name('catatan-pengeluaran-donasi');
    });
});
