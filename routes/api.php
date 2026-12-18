<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use App\Http\Controllers\Api\AuthApiController;
use App\Http\Controllers\Api\CampaignController as ApiCampaignController;
use App\Http\Controllers\Api\CampaignReportController;
use App\Http\Controllers\Api\CampaignShareController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\DonationController as ApiDonationController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\CampaignController;
use App\Http\Controllers\CampaignUpdateController;
use App\Http\Controllers\DonationController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\OperatorRegistrationController;

// Autentikasi API (donatur, operator, admin)
Route::post('/register', [AuthApiController::class, 'register']);
Route::post('/login', [AuthApiController::class, 'login']);
Route::post('/forgot-password', [AuthApiController::class, 'forgotPassword']);
Route::post('/verify-otp', [AuthApiController::class, 'verifyOtp']);
Route::post('/reset-password', [AuthApiController::class, 'resetPassword']);

// Praktikum 5: Pengujian akses khusus admin
Route::middleware('auth:sanctum')->get('/admin-only', function (Request $request) {

    // Periksa apakah pengguna memiliki role admin
    if ($request->user()->role !== 'admin') {

        // Catat aktivitas penolakan akses sesuai struktur audit_logs aktif
        if (Schema::hasTable('audit_logs')) {
            if (Schema::hasColumn('audit_logs', 'user_id')) {
                DB::table('audit_logs')->insert([
                    'user_id' => $request->user()->user_id,
                    'action' => 'UNAUTHORIZED_ACTION',
                    'entity_type' => 'admin_feature',
                    'entity_id' => null,
                    'details' => json_encode([
                        'action' => 'ACCESS_ADMIN_ONLY',
                        'result' => 'DENIED',
                        'status_code' => 403,
                        'route' => $request->path(),
                        'method' => $request->method(),
                        'description' => 'Pengguna bukan admin mencoba mengakses fitur admin',
                    ]),
                    'ip_address' => $request->ip(),
                    'created_at' => now(),
                ]);
            } elseif (Schema::hasColumn('audit_logs', 'actor_id')) {
                DB::table('audit_logs')->insert([
                    'actor_id' => (string) $request->user()->user_id,
                    'actor_type' => 'user',
                    'event_type' => 'UNAUTHORIZED_ACTION',
                    'action' => 'ACCESS_ADMIN_ONLY',
                    'object_type' => 'admin_feature',
                    'object_id' => null,
                    'route' => $request->path(),
                    'method' => $request->method(),
                    'result' => 'DENIED',
                    'status_code' => 403,
                    'request_id' => $request->header('X-Request-ID'),
                    'ip_address' => $request->ip(),
                    'details' => json_encode([
                        'description' => 'Pengguna bukan admin mencoba mengakses fitur admin',
                    ]),
                    'created_at' => now(),
                ]);
            }
        }

        return response()->json([
            'message' => 'Akses ditolak. Hanya admin yang diperbolehkan.'
        ], 403);
    }

    return response()->json([
        'message' => 'Akses admin berhasil.'
    ], 200);
});

// Kampanye, Kategori, Laporan, & Kabar Kampanye (Publik)
Route::get('/report-reasons', [CampaignReportController::class, 'reasons']);
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/campaigns', [ApiCampaignController::class, 'index']);
Route::get('/campaigns/{id}', [ApiCampaignController::class, 'show'])->where('id', '[0-9]+');
Route::post('/campaigns/{id}/share', [CampaignShareController::class, 'store'])->where('id', '[0-9]+');
Route::get('/share/{shareCode}', [CampaignShareController::class, 'showByCode'])->where('shareCode', '[A-Za-z0-9]+');
Route::get('/campaigns/{id}/penggunaan-dana', [ApiCampaignController::class, 'penggunaanDana'])->where('id', '[0-9]+');
Route::get('/campaigns/{campaign}/updates', [CampaignUpdateController::class, 'index'])->whereNumber('campaign');
Route::post('/donations/{id}/confirm', [ApiDonationController::class, 'confirm'])->where('id', '[0-9]+');

// Endpoint terautentikasi (Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', function (Request $request) {
        return $request->user();
    });
    Route::get('/me', [AuthApiController::class, 'me']);
    Route::match(['post', 'put', 'patch'], '/profile', [AuthApiController::class, 'updateProfile']);
    Route::post('/logout', [AuthApiController::class, 'logout']);
    Route::post('/operator-registration', [OperatorRegistrationController::class, 'store']);
    Route::get('/operator-registration/status', [OperatorRegistrationController::class, 'status']);
    Route::get('/celengan', [ApiDonationController::class, 'celengan']);
    Route::post('/campaigns/{id}/report', [CampaignReportController::class, 'store'])->where('id', '[0-9]+');
    Route::get('/my-reports', [CampaignReportController::class, 'myReports']);

    // Riwayat Notifikasi (Semua, Riwayat, Kabar, Status)
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::get('/notifications/{notification}', [NotificationController::class, 'show'])->whereNumber('notification');
    Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead'])->whereNumber('notification');
    Route::patch('/notifications/{notification}/unread', [NotificationController::class, 'markAsUnread'])->whereNumber('notification');

    // Donasi & Transaksi (terintegrasi dengan notifikasi)
    Route::get('/donations', [DonationController::class, 'index']);
    Route::post('/donations', [DonationController::class, 'store']);
    Route::patch('/donations/{donation}/status', [DonationController::class, 'updateStatus'])->whereNumber('donation');

    // Terbitkan Kabar Kampanye (Admin / Operator Kampanye)
    Route::post('/campaigns/{campaign}/updates', [CampaignUpdateController::class, 'store'])->whereNumber('campaign');
});